# genui_xbloom

A Flutter-based **xBloom Studio Controller** demo that integrates **Generative UI (GenUI)** for AI-assisted hardware diagnostics. This project showcases how an AI agent can proactively help users troubleshoot coffee machine issues by injecting interactive UI components ("surfaces") directly into a chat interface.

## Project Overview

- **Purpose**: A demonstration of GenUI and AI orchestration for hardware control and troubleshooting.
- **Core Feature**: When the machine enters an error state (e.g., "Dripper Misaligned"), an AI assistant (powered by Gemini) can be invoked to provide a step-by-step diagnostic workflow using specialized UI components.
- **Architecture**:
  - **Presentation**: `lib/presentation/` contains screens (`XBloomAssistantScreen`) and widgets (`XBloomVisualPanel`).
  - **State Management**: `lib/bloc/` uses `flutter_bloc` (Cubits).
    - `MachineCubit`: Manages the simulated state of the coffee machine (grind size, weight, brewing status).
    - `DiagnosticCubit`: Manages diagnostic-specific actions (motor tests, sensor checks).
  - **GenUI/AI**: `lib/genui/` integrates **Genkit** and **GenUI**.
    - `XBloomDiagnosticOrchestrator`: The central hub connecting the machine state, the AI model, and the GenUI transport.
    - `DiagnosticCatalog`: Defines the dynamic UI components (`diagnostic_step`, `sensor_monitor`, `grinder_jam_resolver`) that the AI can "render".
  - **Entities**: `lib/entities/` contains data models and actions.

## Tech Stack

- **Flutter**: Frontend framework.
- **flutter_bloc**: App state and business logic.
- **genui**: Framework for dynamic AI-driven UI injection.
- **genkit**: Genkit (Dart SDK) for LLM orchestration.
- **googleAI**: Gemini models via `genkit_google_genai`.
- **fvm**: Flutter Version Management.

## Getting Started

### Prerequisites

- [FVM](https://fvm.app/) installed.
- A Google Gemini API Key.

### Building and Running

To run the application, you **must** provide your Gemini API key:

```bash
fvm flutter run --dart-define=GEMINI_API_KEY=YOUR_API_KEY
```

Alternatively, configure your `launch.json` or IDE settings to include this `dart-define`.

### Commands

| Task | Command |
| :--- | :--- |
| **Run App** | `fvm flutter run --dart-define=GEMINI_API_KEY=xxx` |
| **Test** | `fvm flutter test` |
| **Lint** | `fvm flutter analyze` |
| **Fix** | `fvm flutter fix --apply` |
| **Format** | `fvm flutter format .` |

## Development Conventions

- **State Management**: Use `Cubit` for both ephemeral and application state.
- **GenUI Catalogs**: When adding new AI capabilities, define them as `CatalogItem`s in `lib/genui/catalogs/`. Ensure `dataSchema` is accurately defined so the LLM can provide the correct parameters.
- **AI Orchestration**: The `XBloomDiagnosticOrchestrator` handles the mapping between conversation events and the UI.
- **Styling**: Follow the established dark-theme aesthetic (Material 3). Use `XBloomVisualPanel` as a reference for complex UI layouts.
- **API Keys**: **NEVER** commit API keys. Use `--dart-define` or `.env` files (ensuring they are gitignored).
- **Tests**: Add widget tests for new UI components and unit tests for Cubit logic in the `test/` directory.
