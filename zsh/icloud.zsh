# iCloud Drive + Photos via rclone (remote: iclouddrive)
# If mounting fails with "trust token expired" / "Invalid global session":
#   rclone config reconnect iclouddrive:

# _icloud-alive <dir>: true if <dir> is a mounted, working rclone mount.
# A slow listing (cold iCloud cache) counts as alive; only real errors
# (ENOTCONN when rclone died, EIO when the session expired) count as dead.
_icloud-alive () {
  mountpoint -q "$1" || return 1
  local rc
  timeout 30 ls "$1" >/dev/null 2>&1
  rc=$?
  (( rc == 0 || rc == 124 ))
}

# _icloud-drop <dir>: tear down a stale mount and the rclone process behind it.
_icloud-drop () {
  pkill -f "rclone mount .* $1( |\$)"
  fusermount3 -uz "$1" 2>/dev/null
}

# _icloud-auth-ok: check that the rclone session is still valid.
_icloud-auth-ok () {
  local out rc
  echo "Checking iCloud session (approve on your Apple device if prompted)..."
  out=$(timeout 60 rclone lsf iclouddrive: --max-depth 1 2>&1 >/dev/null)
  rc=$?
  (( rc == 0 )) && return 0
  if (( rc == 124 )); then
    echo "iCloud session check timed out (device approval not given?)" >&2
  else
    echo "iCloud session is not valid:" >&2
  fi
  print -r -- "$out" | tail -n 2 >&2
  echo "Run: rclone config reconnect iclouddrive:   (then icloud-mount again)" >&2
  return 1
}

# icloud-mount: mount Drive at ~/iCloudDrive and Photos (read-only) at ~/iCloudPhotos.
# Detects dead mounts (e.g. expired Apple session) and remounts them.
icloud-mount () {
  local dir
  for dir in ~/iCloudDrive ~/iCloudPhotos; do
    if mountpoint -q "$dir" && ! _icloud-alive "$dir"; then
      echo "$dir is mounted but not responding, unmounting"
      _icloud-drop "$dir"
    fi
  done

  if _icloud-alive ~/iCloudDrive && _icloud-alive ~/iCloudPhotos; then
    echo "iCloud Drive and Photos already mounted"
    return 0
  fi

  _icloud-auth-ok || return 1

  if ! _icloud-alive ~/iCloudDrive; then
    \mkdir -p ~/iCloudDrive
    rclone mount iclouddrive: ~/iCloudDrive \
      --vfs-cache-mode full \
      --vfs-cache-max-age 24h \
      --dir-cache-time 1h \
      --daemon \
      --log-file ~/.cache/rclone-icloud.log --log-level INFO \
      && echo "iCloud Drive mounted at ~/iCloudDrive"
  else
    echo "iCloud Drive already mounted"
  fi

  if ! _icloud-alive ~/iCloudPhotos; then
    \mkdir -p ~/iCloudPhotos
    echo "Mounting iCloud Photos (with ADP, approve the request on your Apple device)"
    rclone mount "iclouddrive,service=photos:" ~/iCloudPhotos \
      --read-only \
      --vfs-cache-mode full \
      --vfs-cache-max-age 24h \
      --dir-cache-time 24h \
      --daemon \
      --log-file ~/.cache/rclone-icloudphotos.log --log-level INFO \
      && echo "iCloud Photos mounted at ~/iCloudPhotos"
  else
    echo "iCloud Photos already mounted"
  fi
}

# icloud-umount: unmount both (lazily, so dead mounts don't hang).
icloud-umount () {
  local dir
  for dir in ~/iCloudDrive ~/iCloudPhotos; do
    if mountpoint -q "$dir"; then
      fusermount3 -u "$dir" 2>/dev/null || _icloud-drop "$dir"
      echo "Unmounted $dir"
    fi
  done
}
