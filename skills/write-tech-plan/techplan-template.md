# Name of Feature

- Lead Engineer (Author):
- Lead QA:
- Product Manager (Consulted):
- Reviewer(s):
- Jira epic:
- Date:
- Project size (Medium, Large, X-Large):

### Introduction

The problem, in three short states: current state, gap, future state. A sentence each is enough.

### Required

- High-level description, with a diagram when it helps
  - Other solutions considered, and why we picked this one
  - If this extends an existing feature, a short overview of how that feature works today
- Monitoring and alerting
  - Performance thresholds for new alerts or health checks
  - Logging plan
- Test plan
  - Test cases
  - What unit, integration and end-to-end tests cover
  - Edge cases
- Release plan
  - Feature flags and how they're configured
  - Phased rollout
  - Rollback plan if the change degrades the system
- Level of effort
  - Developers needed and a range of sprints, assuming this is their only priority
- Known risks

### Additional considerations

- Cross-team dependencies
  - Integrations requirements
  - Link to the other team's tech plan
  - Touchpoints between areas of ownership
- Schema and model changes
  - New models, changed models (fields added or removed), existing data migrations
- Business logic
  - API changes: routes, parameters, payloads
  - Jobs
  - Error states
  - Flowcharts
- UI
  - Links to designs
  - UI states
  - New or changed components
  - Error handling
- Infrastructure
  - Performance and scaling
  - Fault tolerance and failure recovery
  - Estimated cost, including third-party integrations
- Security considerations
- Workflow: work that has to happen in order, and work that can run in parallel
- Pre-mortem: "it's six months later and this failed - why?"

### Open questions

Unknowns Product and Engineering should talk through.

### Appendix

Longer code references and queries, linked from the sections above.
