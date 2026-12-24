---
area: {{AREA_NAME}}
generated-at: {{HEAD_SHA}}
generated-on: {{YYYY-MM-DD}}
sources:
  - {{RESOLVED_FILE_1}}
source-commits:   # omit entirely when every source is in-repo
  {{../SIBLING_REPO}}: {{SIBLING_HEAD_SHA}}
shaped-by: []
shaped-by-derived: {{true|false}}
shaped-by-unresolved: {{N}}   # omit entirely when shaped-by-derived is false
# harvest: partial  — never written by a full regen; see SKILL.md § Spec format
---

# {{Area Title}}

## Purpose

{{One short paragraph: what this capability is for and who/what depends on it. Grounded in the code, written for a reader who hasn't opened it.}}

## Requirements

### Requirement: {{Short requirement name}}

The system SHALL {{observable behavior, stated as it actually is in the code — bugs included (flag suspected bugs in the regen diff review, but spec the real behavior)}}.

#### Scenario: {{concrete case name}}

- **Given** {{precondition / state}}
- **When** {{action / input}}
- **Then** {{observable outcome}}

#### Scenario: {{edge / failure case name}}

- **Given** {{...}}
- **When** {{...}}
- **Then** {{...}}

<!--
Authoring rules (for the harvester, not the reader):
- Every Requirement carries ≥1 Scenario — scenarios are the populate-tests join point.
- Stable wording: on regen, keep requirements the code still satisfies VERBATIM;
  the diff must mean "behavior changed", never "rephrased".
- shaped-by is append-only and machine-written (FEATURE-NNN provenance), derived on
  EVERY regen from tasks' commits ∩ this area's sources — not only on --story/--feature
  runs. shaped-by-derived records whether that ran, so an empty list is not mistaken
  for "computed, found nothing". Absent key = never derived.
- shaped-by-unresolved counts feature-linked tasks that left no evidence, as /specs
  regen step 5a's "Attribute only on evidence" paragraph counts them. derived: true is
  not a completeness claim — read the two together or a 16%-evidence answer reads as a
  thorough one. 0 = complete.
-->
