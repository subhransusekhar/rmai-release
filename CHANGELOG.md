# Changelog

## v1.1.0
- **Paper Pro Move support** (`rmai-arm64`); Paper Pro profile included (untested).
- Tablet model detected automatically; screen size, pen and touch settings can be overridden in `config.env`.
- The default tap corner is now **bottom-right** on every model (top-right is the close button). Set `TRIGGER_CORNER=UR` for the old behaviour.
- Paper Pro: picks the black Fineliner before writing for crisp text (`PEN_TOOL=off` to disable); cleaner letter starts and sharp corners.
- Handwriting and drawing labels scale with the screen's pixel density.
- `install.sh` picks the right program for the connected tablet.

## v1.0.0
First public release.
- Handwritten and typed answers; drawings from SVG (diagrams, graphs, flowcharts, chemical structures, engineering drawings).
- Providers: Anthropic, OpenAI, OpenRouter, Gemini, any OpenAI-compatible server; optional second model for drawings.
- Live lookups: web search, weather, time; current date and time in every request.
- Study features: step-by-step working, check my work, quiz with marking, summaries, comparison tables, labels.
- Scientific notation in handwriting (super/subscripts, Greek, arrows, maths symbols); 7 handwriting fonts.
- Long answers continue on a new page; page memory for follow-ups.
- Survives firmware updates.
