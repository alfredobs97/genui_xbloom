<div align="center">

# ☕ GenUI xBloom Studio Controller
### **A Proactive AI-Driven Hardware Diagnostic Demo**

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![GenUI](https://img.shields.io/badge/GenUI-Experimental-FF6F00?style=for-the-badge)](https://pub.dev/packages/genui)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)](LICENSE)

<br/>

**GenUI xBloom** is a premium Flutter demonstration exploring the frontier of **Generative UI**. It reimagines how users interact with hardware errors by transforming a standard chat assistant into a dynamic, context-aware troubleshooting command center.

[**Explore the Code**](#-architecture) • [**Run the Demo**](#-getting-started) • [**Watch it in Action**](#-the-experience)

</div>

---

## 🚀 The Experience

Traditional troubleshooting involves reading manuals or chatting with a bot that sends text links. **GenUI xBloom** flips this script. When the simulated coffee machine detects a hardware misalignment, the AI doesn't just "talk"—it **acts** by injecting custom-built diagnostic tools directly into the conversation.

### ✨ Core Features
- **Proactive Failure Detection**: The system monitors hardware telemetry and triggers AI assistance the moment an anomaly is detected.
- **Dynamic Surface Injection**: The AI agent intelligently decides which diagnostic tools to render (e.g., motor tests, sensor monitors, or jam resolvers).
- **Bi-Directional Communication**: Real-time feedback loop between the LLM and the physical state via BLoC/Cubit.
- **Industrial Aesthetic**: A high-fidelity dark mode UI inspired by modern premium coffee equipment.

---

## 🧠 What is Generative UI (GenUI)?

**Generative UI** represents a paradigm shift in how we build user interfaces. Instead of statically designing every possible screen and state, GenUI allows an AI agent to dynamically select, configure, and "inject" specific UI components (surfaces) into a conversation based on the user's intent and the application's current state.

In this project, GenUI is used to:
1. **Reduce Friction**: The user doesn't have to navigate deep menus to find a diagnostic tool; the tool finds the user.
2. **Contextual Precision**: The AI provides exactly the UI needed for the specific error—no more, no less.
3. **Interactive Reasoning**: The LLM uses the results of hardware actions (like a motor test) to decide the next step in the troubleshooting flow.

**Learn more about Flutter & GenUI:**  
Explore the official [GenUI Package Documentation on pub.dev](https://pub.dev/packages/genui) to understand how to build your own dynamic AI interfaces.

---

## 🏗 Architecture

The project is built on a robust, multi-layered architecture designed for scalability and clean separation of concerns.

| Layer | Responsibility | Key Components |
| :--- | :--- | :--- |
| **Presentation** | High-fidelity UI & Chat Interface | `XBloomAssistantScreen`, `VisualPanel` |
| **State (BLoC)** | Hardware Logic & Telemetry | `MachineCubit`, `DiagnosticCubit` |
| **Orchestration** | AI ↔ Hardware Bridge | `XBloomDiagnosticOrchestrator` |
| **GenUI** | Dynamic Component Injection | `DiagnosticCatalog`, `GenkitTransport` |
| **AI Model** | Delegate UI creation | Google Gemini models |

---

## 🛠 Technical Setup

### 1. Prerequisites
- **FVM**: We use [FVM](https://fvm.app/) to ensure consistent Flutter versions.
- **API Key**: A Google Gemini API Key is required. [Get one here](https://aistudio.google.com/).

### 2. Running Locally
Clone the repository and run with your API key:

```bash
# Clone the repo
git clone https://github.com/alfredobs97/genui_xbloom.git

# Install dependencies
fvm flutter pub get

# Run with Gemini API Key
fvm flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE
```

---

## ⚖️ Disclaimer & Inspiration

**Educational Demo Only**
This project is an independent creation by **Alfredo Bautista** to demonstrate **GenUI** implementation patterns. 

- **Inspiration**: The visual language and industrial design are inspired by the **xBloom Studio** coffee machine.
- **Affiliation**: This project is **not affiliated, endorsed, or authorized** by xBloom.
- **Purpose**: All hardware interactions are simulated. No actual coffee was brewed during the development of this code (unfortunately).

---

## 🤝 Contributing

We welcome contributions that push the boundaries of what's possible with Flutter and AI.

1. **Fork** the repository.
2. **Branch** out (`git checkout -b feature/ui-improvement`).
3. **Commit** your changes.
4. **Push** and open a **Pull Request**.

---

## 👨‍💻 About the Author

<table align="center">
  <tr>
    <td align="center">
      <img src="https://drive.google.com/file/d/1RzhdixZFzmm_-KTwnS-vQX0xq0Ieb0R6/view?usp=sharing" width="300px;" alt="Alfredo Bautista"/><br />
      <sub><b>Alfredo Bautista</b></sub><br />
      <b>Google Developer Expert</b><br />
      <i>Flutter & Dart</i>
    </td>
  </tr>
</table>

<div align="center">

[![Portfolio](https://img.shields.io/badge/Portfolio-Visit%20Website-9C27B0?style=for-the-badge&logo=google-chrome&logoColor=white)](https://alfredo-bautista-portfolio.web.app/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/alfredo-bautista-santos-179b2b105/)

</div>

---
<div align="center">
Built with 💙 and ☕ by a Flutter GDE.
</div>
