# FY24 R&D Core Activity - L4S-LLM for Industrial Telemetry

Draft R&D tax incentive core-activity write-up for FY24: an LLM-enhanced Low Latency, Low Loss, Scalable Throughput (L4S) networking layer for telemetry from rental mining and industrial equipment. From `Misc/FY24_L4S_LLM_RnD.txt` (undated draft).

**Project title:** LLM-Enhanced Low Latency, Scalable Networking (L4S-LLM) for Industrial Telemetry Systems

**Core activity name:** LLM-Enhanced Low Latency, Scalable Networking (L4S-LLM) for Telemetry-Driven Industrial Systems

## Related project

Design, development and experimental validation of an AI-driven networking and optimisation platform for a company running large fleets of rental mining and industrial equipment. Embedded devices on each asset record and transmit usage, geolocation, diagnostics, safety indicators and compliance telemetry over private LTE, Wi-Fi, Ethernet backhaul and satellite links.

The project investigates whether Large Language Models, combined with L4S networking, can dynamically optimise transmission, congestion control, traffic prioritisation and system-level decisions in these constrained, changing environments.

## Hypothesis

It is technically feasible to integrate LLMs into L4S-enabled networks to give adaptive, context-aware optimisation of telemetry from embedded industrial devices. Specifically:

- LLMs can reason over real-time and historical network telemetry: latency, congestion, ECN markings, packet loss, bandwidth.
- LLMs can bring business context (asset criticality, equipment state, safety relevance) into networking decisions.
- LLM policy recommendations can steer congestion control, telemetry sampling rates and traffic prioritisation.
- L4S + LLM will beat static or heuristic configurations on latency, reliability and cost.

The benefit should be greatest where network conditions change fast and telemetry streams differ greatly in criticality.

## Knowledge gap

1. **Static networking** - embedded stacks use fixed congestion control and thresholds, poorly suited to changing device density, link quality and operational importance.
2. **No semantic awareness** - optimisation uses only numeric metrics (RTT, throughput, loss) and cannot tell safety, billing, compliance or routine diagnostic data apart.
3. **Under-used L4S** - L4S provides low-latency ECN signalling but no higher-level decision-making to interpret and act on it across complex systems.
4. **No AI network reasoning** - no production systems were found that use LLMs to reason about network behaviour, generate traffic policy or recommend telemetry optimisation.

Together these pointed to the need for a reasoning layer above the transport stack.

## Variables

- Telemetry frequency and payload size
- Network type and link variability
- ECN marking rates and congestion feedback
- L4S congestion window behaviour
- LLM context window size and inference latency
- Policy execution timing and stability
- Asset criticality and operational state

These interact non-linearly, so behaviour could not be predicted without experiment.

## Measurement

- End-to-end latency (P50, P95, P99)
- Packet loss under congestion
- Telemetry freshness and completeness
- Bandwidth efficiency
- LLM inference latency and overhead
- Stability under stress

Baseline: static heuristic configurations.

## Validation and nullification

| Validated if | Nullified if |
|---|---|
| Measurable latency reduction under congestion | No measurable improvement over baseline |
| Better prioritisation of critical telemetry | Excessive inference latency |
| Lower bandwidth without data loss | Instability or unpredictability |
| Stable, predictable behaviour | Fails to generalise across environments |
| Works across heterogeneous networks | |

## Intended new knowledge

- LLM-assisted networking architectures
- Cognitive congestion control
- AI-driven telemetry optimisation
- Practical LLM deployment alongside embedded systems
- Business context in network control

## Sources investigated

L4S RFCs and IETF drafts; embedded networking literature; industrial IoT telemetry architectures; research on AI-driven network control; studies on LLM inference latency and deployment. Because the domains had not been combined before, a competent professional could not reliably predict the outcome in advance.

## Experiment

A prototype L4S-LLM networking layer in five phases:

1. Signal ingestion and normalisation
2. LLM-based network reasoning
3. Dynamic policy generation
4. L4S transport adjustment
5. Stress testing and evaluation

## Evaluation

Automated network instrumentation, time-series telemetry analysis, comparative SLA compliance metrics, cost modelling and engineering stability reviews.

## Conclusion (income period)

LLM-assisted L4S networking was shown to be technically feasible, with measurable improvements in latency control, data prioritisation and network efficiency for industrial telemetry. LLMs can act as reasoning engines for networking decisions.

## Supporting activities

1. Literature review and architecture design
2. Telemetry data modelling
3. LLM prompt engineering
4. Prototype development and simulation
5. Project management and technical oversight
