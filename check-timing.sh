#!/usr/bin/env bash
# Report hardware flip and raster timing. No files are written to disk.
set -euo pipefail
export LC_ALL=C

analyze_timing() {
    gawk '
    function median(values, n, sorted) {
        n = asort(values, sorted, "@val_num_asc")
        return (sorted[int((n + 1) / 2)] + sorted[int((n + 2) / 2)]) / 2000
    }
    function report_scanouts(h, mode,     i,j,n,gap) {
        if (!count[h][mode]) return
        j=1
        for (i=1;i<=count[h][mode];i++) {
            while (j<=nt[h] && top[h][j]<latch[h][mode][i]) j++
            if (j<=nt[h]) gap[++n] = top[h][j]-latch[h][mode][i]
        }
        if (n) printf "  %s median latch to first active line %.1f us (%d pairs)\n",mode,median(gap),n
        else printf "  %s has no matching hardware raster samples\n",mode
    }
    /nvidia-drm: (flip|raster) head=/ {
        sub(/^.*nvidia-drm: /,"")
        split($0,kv,/[ =]/)
        h = kv[3]; t = kv[5]+0; cb = kv[7]+0
        if ($1 == "raster") {
            if (t) top[h][++nt[h]] = t
            next
        }
        total[h]++
        if (!t) next
        delay[h][++valid[h]] = cb-t
        if (kv[9]) tearing[h]++
        else {
            mode = kv[11] ? "VRR" : "Fixed"
            latch[h][mode][++count[h][mode]] = t
        }
    }
    END {
        if (!length(total)) {
            print "No primary flips recorded. Keep the game visible during capture." > "/dev/stderr"
            exit 1
        }
        for (h in total) {
            printf "Head %d, %d/%d fresh latches, %d tearing flips, %d VRR scanouts, %d fixed scanouts\n", h,valid[h],total[h],tearing[h],count[h]["VRR"],count[h]["Fixed"]
            if (valid[h]) printf "  Median latch to callback %.1f us\n", median(delay[h])
            report_scanouts(h,"VRR")
            report_scanouts(h,"Fixed")
        }
    }'
}

if [[ $* == --stdin ]]; then
    analyze_timing
    exit
fi
if (( EUID != 0 || $# != 0 )); then
    echo "Usage: sudo ./check-timing.sh" >&2
    exit 1
fi

control=/proc/dynamic_debug/control
if [[ ! -w $control || $(cat /sys/module/nvidia_drm/parameters/vblank) != Y ]]; then
    echo "This check needs kernel dynamic debug and nvidia-drm vblank=1." >&2
    exit 1
fi
sites=$(grep -E '\[nvidia_drm\].*nvidia-drm: (raster|flip) head=' "$control" || :)
if [[ $(grep -c . <<< "$sites") != 2 ]] || grep -qE ' =[a-zA-Z]*p' <<< "$sites"; then
    echo "Expected the two disabled timing probes from the patched NVIDIA driver." >&2
    exit 1
fi

set_timing_debug() {
    printf 'module nvidia_drm format "nvidia-drm: raster head=" %sp\nmodule nvidia_drm format "nvidia-drm: flip head=" %sp\n' "$1" "$1" > "$control"
}
echo "Switch to the game. Sampling begins in five seconds and lasts five seconds." >&2
sleep 5
trap 'set_timing_debug -' EXIT
trap 'exit 130' INT TERM HUP
set_timing_debug +
{ timeout 5s dmesg --follow-new --notime || test "$?" -eq 124; } | analyze_timing
