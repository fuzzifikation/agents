# Sources for the subagent delegation law

The SA rules in `law/subagent-rules.instructions.md` cite these entries by number. This file stays upstream in `fuzzifikation/agents` and is not vendored as a skill into consumer repos. Re-check any dated figure before repeating it.

## Reference list

1. Cognition, *Don't Build Multi-Agents*: https://cognition.com/blog/dont-build-multi-agents
2. vLLM, *Automatic Prefix Caching* and *Optimization* (leading-block reuse; preemption by recompute): https://docs.vllm.ai/en/latest/features/automatic_prefix_caching.html
3. Chroma, *Context Rot* (input length against accuracy, 18 models, 194,480 calls): https://research.trychroma.com/context-rot
4. Panickssery, Bowman & Feng, *LLM Evaluators Recognize and Favor Their Own Generations*: https://arxiv.org/abs/2404.13076
5. Huang et al., *Large Language Models Cannot Self-Correct Reasoning Yet* (ICLR 2024): https://arxiv.org/abs/2310.01798
6. Aider, *Leaderboards* (effort against score and cost) and *Architect* (strong planner, cheap editor): https://aider.chat/docs/leaderboards/
7. Timeout escalation across 36 open-weight coding agents, arXiv:2611.24324: https://arxiv.org/abs/2611.24324
8. *SuperScout*, small-model handoff on SWE-bench Pro, with the ablation where always choosing the cheapest fixer matched the routed system, arXiv:2608.04804: https://arxiv.org/abs/2608.04804
9. *Who&When*, failure attribution in multi-agent traces, arXiv:2505.00212: https://arxiv.org/abs/2505.00212
10. *Large Language Monkeys: Scaling Inference Compute with Repeated Sampling*, arXiv:2407.21787: https://arxiv.org/abs/2407.21787
11. *Are More LLM Calls All You Need?* (accuracy non-monotone in call count), arXiv:2403.02419: https://arxiv.org/abs/2403.02419
12. Overthinking: chain-of-thought length impairing reasoning, with a domain-dependent optimum, arXiv:2502.18080: https://arxiv.org/abs/2502.18080
13. `dsh-tool-subagent` and `dsh-subagent` in the installed runtime, read 2026-12-14: route inheritance, the reasoning-effort default on an explicit route, and the model-selection policy gate.
