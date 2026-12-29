# Villa Sense: A Formally Specified AI-Integrated IoT Platform for Smart Villa Management

**Research-oriented extension of the undergraduate thesis project, Villa Sense: IoT-based Smart Villa Management System.**

<p align="center">
  <img width="252" height="256" alt="Smart Villa project preview QR code" src="https://github.com/user-attachments/assets/87078a3d-9d8f-49e1-b7b9-c2ef4a0bdcb3" />
</p>

<p align="center">
  <strong>AI-Integrated IoT · Smart Home Automation · Conversational AI · Device Interoperability · Energy Management</strong>
</p>

---

## 1. Overview

Villa Sense is a research-oriented extension of an undergraduate thesis project focused on developing an IoT-based smart villa management system.

The original project introduced a mobile application for managing villa environments, monitoring different zones, controlling smart devices, and supporting intelligent interactions. Building on this foundation, the refined work develops a more comprehensive system architecture that integrates Internet of Things (IoT) technologies, conversational artificial intelligence, device interoperability, deterministic access control, and energy management.

The proposed platform aims to provide a unified environment in which users can monitor and manage multiple devices through a common interface while maintaining reliable, secure, and context-aware automation.

This research develops a formal system model, architectural design, mathematical definitions, research hypotheses, and an evaluation methodology for the proposed platform.

**Current research status:** The work is at the system-design and formal-specification stage. The complete proposed platform has not yet been implemented or experimentally evaluated.

## 2. Research Document

The refined research document is available in this repository:

**Title:** Villa Sense: A Formally Specified AI-Integrated IoT Platform for Smart Villa Management and Context-Aware Automation

**Researcher:** Yeasin Arafath

**Academic affiliation stated in the research document:** Computer Technology, Harbin Institute of Technology, Shenzhen, China.

The document presents the system architecture, problem formulation, proposed technical components, mathematical models, research hypotheses, and an experimental evaluation strategy.

## 3. Background and Motivation

Modern smart residential environments contain different sensors, appliances, controllers, and connected devices. However, these devices often operate through separate applications and communication protocols, making unified management difficult.

Several challenges motivate this research:

- **Device interoperability:** Different manufacturers use different device capabilities, communication protocols, data formats, and control interfaces.
- **Fragmented management:** Users often need multiple applications to monitor and control different devices.
- **Safe AI interaction:** Language models may misunderstand user requests or rely on outdated device information. Their outputs should not directly authorize physical device operations.
- **Energy management:** Efficient energy consumption requires reliable measurements, forecasting, and automation under user-defined comfort and safety constraints.
- **Security and privacy:** Smart residential environments contain sensitive information about occupants, device usage, and household activities.

Villa Sense addresses these challenges through a unified architecture that combines intelligent assistance with explicit authorization, device abstraction, and verification mechanisms.

## 4. Research Objectives

The main objective is to design a formally specified, AI-integrated IoT platform for intelligent and context-aware smart villa management.

The specific objectives are:

1. Develop a unified property-device model that supports different devices, capabilities, rooms, and residential properties.
2. Design an interoperable communication architecture using MQTT and device-specific adapters.
3. Integrate conversational AI and Retrieval-Augmented Generation (RAG) for natural-language interaction and knowledge-grounded assistance.
4. Separate AI-generated command interpretation from deterministic authorization and physical device execution.
5. Develop a framework for monitoring energy consumption, forecasting usage, detecting anomalies, and supporting constrained automation.
6. Establish research hypotheses and a reproducible evaluation methodology for assessing the proposed platform.

## 5. Proposed System Architecture

The proposed architecture consists of six logical layers:

1. **User Interface Layer:** A mobile application for dashboards, room navigation, device management, notifications, and conversational interaction.
2. **Identity and API Services:** User authentication, property membership, role management, and backend API access.
3. **AI and Knowledge Services:** Natural-language understanding, intent interpretation, document retrieval, and RAG-supported responses.
4. **Policy and Automation Layer:** Deterministic authorization, safety checks, automation rules, and command validation.
5. **Messaging and Device Integration Layer:** MQTT-based communication, smart gateways, and device-specific adapters.
6. **Analytics and Data Storage Layer:** Device telemetry, energy records, command history, forecasting, anomaly analysis, and model-related information.

The architecture separates probabilistic AI-based interpretation from deterministic policy enforcement. AI services may propose an action, but the policy engine must validate the request before it can be dispatched to a physical device.

## 6. Main Research Components

### 6.1 Property-Device Graph and Capability Model

A logical property-device graph is proposed to represent users, properties, rooms, devices, sensors, and automation rules.

Device-specific capabilities are mapped into a common platform-level representation. This allows different devices to be managed through a consistent application workflow, even when their native interfaces and communication protocols differ.

### 6.2 MQTT-Based IoT Messaging and Interoperability

MQTT is proposed as the messaging protocol for communication between the backend and connected devices.

The proposed topic structure separates:

- Device telemetry
- Reported device state
- Device commands
- Command acknowledgements
- Device availability

The design also considers command identifiers, idempotency, expiration, message correlation, and device-level verification.

### 6.3 Conversational AI and Retrieval-Augmented Generation

A conversational AI assistant is proposed to help users interact with the smart villa using natural language.

RAG is used as a proposed approach for retrieving relevant information from device manuals, product specifications, supported-device documentation, and troubleshooting resources.

The system distinguishes between answering informational questions and executing physical device operations. Retrieved information and AI-generated intent do not replace backend authorization.

### 6.4 Deterministic Authorization and Safe Command Execution

A dedicated policy engine validates AI-generated command proposals before execution.

The proposed validation considers:

- User identity and property membership
- User roles and permissions
- Target device and supported capability
- Valid command parameters
- Telemetry freshness and quality
- Command expiration and duplication
- Safety constraints and verification requirements

This separation is intended to prevent unauthorized, invalid, ambiguous, or outdated commands from reaching physical devices.

### 6.5 Energy Forecasting and Anomaly Detection

The research proposes an analytical framework for understanding residential energy consumption.

Potential components include:

- Energy consumption forecasting
- Detection of unusual consumption patterns
- Comparison of forecasting models
- Energy optimization under user-defined constraints
- Monitoring of comfort and safety conditions

The research recognises that representative residential energy data will be required to validate models for actual villa environments.

### 6.6 Constrained Automation

The proposed automation framework considers energy efficiency together with occupant comfort, safety, and access restrictions.

Rather than optimising energy consumption alone, the system is designed to respect predefined operating constraints and support user confirmation or manual overrides where necessary.

## 7. Research Questions

The refined work identifies four main research questions:

- **RQ1:** How can a capability model of a property represent different device types in a residential building with multiple brands?
- **RQ2:** How can natural-language inputs be translated into physical device operations while preventing commands that violate deterministic authorization policies?
- **RQ3:** When and to what extent can RAG improve answers to user questions about products and property information compared with an LLM alone?
- **RQ4:** Can user-defined comfort and safety limits be enforced while optimising the energy efficiency of a smart villa?

## 8. Research Hypotheses

Five hypotheses are proposed for future experimental investigation:

| Hypothesis | Research focus |
|---|---|
| H1 | Different physical device adapters can expose the same tested canonical capability through a unified application workflow. |
| H2 | RAG-supported responses can improve evidence-supported answer accuracy compared with an LLM-only baseline. |
| H3 | Unauthorized, unsupported, expired, and ambiguous commands can be rejected before broker dispatch. |
| H4 | A selected forecasting model can reduce chronological holdout error compared with persistence and seasonal-naive baselines. |
| H5 | Constrained automation can reduce energy consumption or cost without violating predefined comfort, access, or safety requirements. |

These are proposed research hypotheses, not experimentally established findings.

## 9. Proposed Evaluation Methodology

The research outlines a future evaluation framework covering the following areas:

| Evaluation area | Proposed evaluation |
|---|---|
| Device interoperability | Capability mapping, device compatibility, and command verification |
| Command reliability | Verified execution success, latency, timeout, and failure rates |
| AI intent understanding | Exact-match accuracy and macro-F1 |
| Knowledge grounding | Evidence-supported answer accuracy, citation correctness, and abstention quality |
| Security | Unauthorized command rejection and policy compliance |
| Energy forecasting | MAE, RMSE, and WAPE |
| Anomaly detection | Precision, recall, F1, and false alarms where suitable labels exist |
| Automation | Energy use, comfort constraints, safety violations, and policy overrides |
| Usability | Task completion, task time, and System Usability Scale (SUS) |

The proposed methodology includes chronological data splitting for forecasting, comparison against appropriate baselines, predefined test conditions, and reporting of uncertainty and failure cases.

No experimental performance claims are made at this stage.

## 10. Original Thesis and Research Development

This repository represents the refined research development of the original undergraduate thesis project.

**Original BSc thesis project:**

[Villa Sense: IoT-based Smart Villa Management System](https://github.com/YeasinArafathShahin/smart-villa-management-system)

The original project focused on developing a smart villa management application and its associated intelligent components.

The refined research extends the initial concept through:

- A more comprehensive and formally defined property-device model.
- A layered architecture for AI-integrated IoT management.
- A clearer separation between conversational AI and physical device authorization.
- MQTT messaging conventions and device interoperability design.
- Formal definitions for telemetry freshness, command execution, and energy-related operations.
- Research hypotheses, evaluation metrics, and a reproducible experimental plan.
- Explicit consideration of security, privacy, safety, and limitations.

The two repositories represent different stages of the Villa Sense project: the original undergraduate implementation and its subsequent research-oriented architectural refinement.

## 11. Proposed Technologies and Tools

The research architecture considers the following technologies and technical areas:

- **Mobile application:** Flutter and Dart
- **IoT communication:** MQTT
- **AI and language models:** Large Language Models (LLMs) and Retrieval-Augmented Generation (RAG)
- **Device integration:** Smart gateways and device-specific adapters
- **Data analytics:** Statistical methods and machine-learning models
- **Energy management:** Forecasting, anomaly detection, and constrained optimisation
- **Backend services:** API-based and modular service architecture

These are proposed technologies and architectural choices. Their final implementation and evaluation remain part of future development.

## 12. Current Status and Future Work

The current research work has established the conceptual architecture, formal system model, research questions, hypotheses, and evaluation methodology.

The next development stages include:

1. Implementing the backend services and property-device model.
2. Integrating an MQTT broker and at least two device adapters.
3. Developing the RAG-based knowledge service and controlled AI command interpretation.
4. Implementing and testing deterministic authorization and command verification.
5. Collecting suitable residential energy data and evaluating forecasting methods.
6. Conducting controlled experiments to assess interoperability, reliability, security, and automation.
7. Documenting experimental results, limitations, and reproducibility details.

A limited physical testbed and subsequent experiments are required before making claims about actual system performance, reliability, or energy savings.

## 13. Limitations

This research document currently presents a system design and evaluation plan rather than a fully implemented platform.

The following limitations remain:

- The proposed architecture has not yet been validated through a complete physical IoT implementation.
- No quantitative experimental results are currently reported.
- Device interoperability requires testing across different manufacturers, firmware versions, and communication environments.
- Energy forecasting requires representative residential energy-consumption data.
- AI-assisted interaction requires evaluation using predefined questions, command test cases, and appropriate baselines.
- Security, privacy, and usability need further practical validation.

These limitations define important directions for future implementation and research.

## 14. Research Contribution

The main contribution of this work is a structured design for integrating smart villa management, conversational AI, IoT interoperability, deterministic command authorization, and energy-aware automation within a unified platform.

Particular attention is given to the separation of AI-generated intent from physical device control, ensuring that intelligent assistance operates within explicitly defined permissions and safety constraints.

The work also establishes a formal basis for future implementation and systematic evaluation of the proposed platform.

## 15. References

The research document discusses relevant literature on:

- Smart home architectures and IoT gateways
- MQTT messaging and device interoperability
- Retrieval-Augmented Generation
- Building energy forecasting and anomaly detection
- IoT cybersecurity and trustworthy AI
- Model-predictive control and building energy management

The complete bibliography and publication details are provided in the research document.

## 16. Acknowledgement

This work is an extended research development of the undergraduate thesis project, *Villa Sense: IoT-based Smart Villa Management System*, by Yeasin Arafath.

The original project and this refined research document are maintained in separate repositories to distinguish the initial application development from the subsequent research-oriented system design.

---

**Researcher:** Yeasin Arafath  
**Research area:** AI-Integrated IoT, Smart Home Systems, Conversational AI, Device Interoperability, and Intelligent Automation

**Original thesis repository:** [smart-villa-management-system](https://github.com/YeasinArafathShahin/smart-villa-management-system)
