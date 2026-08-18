# CEO — Cross-Project Learnings

<!-- Updated after each project. Capture patterns, not narratives. -->

## Technical/operational stakeholders leave the CEO-lens questions blank — push for them

When scoping a build for a technical or operational sponsor (a head-of-function, an ops leader), the CEO-lens questions are the ones most likely to come back **blank** on a discovery interview: *who is the buyer/champion, what is the differentiator, and what is the specific demo/decision moment.* Data and feature questions get answered in detail; the "why now / who buys it" questions get skipped — because they're not the sponsor's native frame.

Push for them explicitly, because each reranks the build:
- **The buyer determines v1.** A producer-retention play, an internal-efficiency play, and an exec-optics play produce different feature orders from the same request. An unnamed buyer means unranked features.
- **The differentiator sets the wedge.** "Faster than the thing they do today" vs. "feature parity with an incumbent" are different products. If an incumbent tool already exists, ask what's wrong with it — the gap is usually the wedge.
- **The demo/decision moment tunes emphasis.** Who's in the room and what they must believe changes what the demo leads with.

Don't accept "we'll figure out the buyer later." Ten minutes of pushback here is worth more than any feature.

*First seen: commercial-insurance claims-UI (2026-07). §1 (why-now/buyer) and the demo-moment question came back blank while data/feature sections were fully answered; once pushed, the buyer ("producers + CEO + head of ops") and the differentiator ("faster than a phone call; our existing portal isn't great") materially reshaped scope.*
