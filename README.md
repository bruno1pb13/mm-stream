# MMM-stream

Streams any web page (e.g. [MagicMirror²](https://magicmirror.builders/)) as an HLS video feed using headless Chromium, Xvfb, and ffmpeg — no physical display required.

## How it works

1. **Xvfb** creates a virtual framebuffer
2. **Chromium** renders the target URL inside it
3. **ffmpeg** captures the framebuffer and encodes it as HLS
4. **nginx** serves the `.m3u8` playlist and `.ts` segments on port `8888`

The stream is available at `http://<host>:8888/live.m3u8` and plays in VLC, Safari, or any HLS-compatible player/Chromecast receiver.

## Usage

### Standalone

```yaml
# docker-compose.yml
services:
  mm-stream:
    build: .
    ports:
      - "8888:8888"
    environment:
      - MM_URL=http://your-magicmirror-host:8080
    shm_size: 256m
```

```bash
docker compose up -d
```

### As a sidecar to MagicMirror

```yaml
services:
  magicmirror:
    image: magicmirror-custom:latest
    ports:
      - "8080:8080"

  mm-stream:
    build:
      context: https://github.com/bruno1pb13/mm-stream.git
    depends_on:
      - magicmirror
    ports:
      - "8888:8888"
    environment:
      - MM_URL=http://magicmirror:8080
    shm_size: 256m
```

## Environment variables

| Variable     | Default                        | Description                  |
|--------------|--------------------------------|------------------------------|
| `MM_URL`     | `http://magicmirror:8080`      | URL of the page to capture   |
| `RESOLUTION` | `1280x720`                     | Capture resolution           |
| `FRAMERATE`  | `5`                            | Frames per second            |
| `BITRATE`    | `800k`                         | ffmpeg video bitrate         |

## Notes

- `shm_size: 256m` is required — Chromium crashes with the default 64 MB shared memory.
- `fonts-noto-color-emoji` is included so flag emojis render correctly in the stream.
- Low framerate (5 fps) is intentional for a dashboard display — raise it if you need smoother video.
