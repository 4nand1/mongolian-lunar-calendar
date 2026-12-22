# Mongolian Lunar Calendar (Bileg)

<img src="icon.png" width="96" alt="Bileg icon">

The Mongolian lunisolar calendar in your Mac's menu bar. It shows today's lunar day, and clicking it opens a monthly calendar. Works offline.

![Bileg](screenshot.png)

- Optional launch at login
- Today's lunar month, day and year name
- Lunar day number on every day of the monthly calendar
- Public holidays and a countdown to Tsagaan Sar (Lunar New Year)
- Offline, no extra permissions needed, macOS 13+

## Install

Built for Apple silicon and Intel. Not tested on an Intel Mac.

1. Download `Bileg.zip` from [Releases](../../releases), unzip it and move `Bileg.app` to Applications.
2. The app is not notarized, so the first time go to **System Settings → Privacy & Security → Open Anyway**.

To build it yourself: `./build.sh`

## How accurate is it?

The calendar rules (Tögsbuyant system) follow Svante Janson's paper [Tibetan calendar mathematics](https://arxiv.org/abs/1401.6285). `Bileg --selftest` checks:

- First day of Tsagaan Sar for 2000–2030 (31/31)
- Leap months for 2000–2019
- Every skipped and repeated day in 2012
- First day of Tsagaan Sar for 2026–2036 against an independent list ([qppstudio.net](https://www.qppstudio.net/global-holidays-observances/tsagaan-sar-mongolian-new-year.htm)) (11/11)
- Government holidays for 2026 (Tsagaan Sar, Ikh Düichen, Genghis Khan Day)

The first three come from a single source (that paper). Its author notes the results were not compared against calendars printed in Mongolia and that some published lists disagree. If you find a mismatch, please open an issue.

Astrological information such as haircut days and lucky seats is not included: there is no reliable source for it yet.

## More small Mac tools

- [Mixi](https://github.com/4nand1/mixi): per-app volume
- [TextCrop](https://github.com/4nand1/textcrop): copy text from anywhere on screen
- [File Shrinker](https://github.com/4nand1/file-shrinker): shrink files to fit an upload limit
- [Mongolian Amount Writer](https://github.com/4nand1/mongolian-amount-writer): Mongolian amount in words

MIT

## Design

The rules shared by all these tools: [DESIGN.md](DESIGN.md).
