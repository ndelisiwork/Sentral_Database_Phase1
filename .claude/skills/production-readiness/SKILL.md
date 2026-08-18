---
name: production-readiness
description: Detect theater code before shipping to main — stubs, tautology tests, silent failures, mock-in-production, feature-flag graveyards, hardcoded responses in live paths, comment-coded incompleteness. Use as the final gate before code leaves a branch, when cutting a release, or when accepting AI-authored code as done. Not a general code review.
---

# Production Readiness

## When to Use
- Before shipping code to `main` — the final gate before work leaves a branch
- When the Reviewer is doing a production-readiness pass on any change
- When the Versioner is about to cut a release
- Any time AI-authored code is being accepted as "done" and you want a distinct pass focused on whether the claim holds up
- When inheriting work where you're not sure if the previous agent actually finished

## Overview
This skill encodes how to tell real code from code that looks like it works but doesn't. It specifically targets the failure mode where AI-authored (or rushed human) code claims completion while leaving stubs, mocks, silent failures, or placeholders in production paths.

This is NOT a general code review — that's `agents/reviewer.md`. This is NOT a pre-commit hygiene check — that's `hooks/pre-commit.md` (console.log, secrets, commented-out code, etc.). Those checks are upstream; this skill assumes they've passed and asks a narrower question: **is the code actually doing what it claims, or is it theater?**

Theater code is especially dangerous because it passes most other gates. It compiles, it lints, it has tests, it doesn't crash. The only thing it doesn't do is work.

## Key Patterns

### Stub Detection
**Context:** Any code path that claims to implement behavior.
**Approach:** Search for explicit and implicit stubs:
- `throw new Error('not implemented')`, `raise NotImplementedError()`, `pass  # TODO`, `return null  // TODO`
- Empty function bodies in non-interface, non-abstract code
- Methods that only call `super()` with no added logic when the class name implies it does more
- Handlers that accept arguments and ignore them

A stub is fine when it's labeled an interface or abstract base. A stub in a class named `EmailService.send()` that the rest of the system calls as if it works is theater.
**Example:**
```python
# Theater — the signature promises sending; the body promises nothing
def send_invoice(self, customer_id: str, amount: Decimal) -> InvoiceReceipt:
    # TODO: wire up Stripe
    return InvoiceReceipt(id="stub", status="sent")
```

### Test-Claim Verification
**Context:** Code that claims to have test coverage for its behavior.
**Approach:** Open the tests. Look for:
- `.skip`, `xit`, `it.todo`, `@pytest.mark.skip`, `@unittest.skip` on the tests supposedly covering the feature
- Tautology assertions: `assert True`, `expect(1).toBe(1)`, `expect(result).toBeDefined()` on something that cannot be undefined
- Tests that call the function but never assert on its return or side effects
- Tests that only verify mocks were called, never that the real output was correct

A test that passes without meaningful assertion is worse than no test — it produces false confidence. "100% coverage" with tautology assertions is theater wearing a green checkmark.
**Example:**
```javascript
// Theater — test "passes" but verifies nothing
test('calculates total correctly', () => {
  const result = calculateTotal([1, 2, 3]);
  expect(result).toBeDefined();  // Will pass for any non-undefined return
});
```

### Mock-in-Production
**Context:** Any class or module that touches external systems (databases, APIs, file systems, payment processors, email providers).
**Approach:** Search for mock or fake returns in production code paths. Patterns to look for:
- Hardcoded response objects in adapter classes (`return { id: 1, name: 'test' }` inside what should be a live API client)
- "Fake" or "Stub" classes being instantiated in non-test code
- Environment checks that silently substitute mocks in production-like environments
- Dependency injection configs that point production to a mock implementation

Test doubles belong in tests. Mock returns in adapters shipped to main are theater.
**Example:**
```typescript
// Theater — class pretends to call the API, returns a canned response
class StripeClient {
  async createCharge(amount: number, token: string): Promise<Charge> {
    return { id: 'ch_fake_123', status: 'succeeded', amount };
  }
}
```

### Silent-Fail Error Handlers
**Context:** Any try/catch block in shipped code.
**Approach:** Inspect every catch block for three patterns:
1. **Catch and ignore** — `catch (e) { }` or `except: pass`. The operation failed; nobody knows.
2. **Catch and log-only** — logs the error but returns as if it succeeded. Caller sees success; reality was a failure.
3. **Catch and fake-success** — returns a fallback success value (`return { success: true, data: [] }`) when the real operation errored. The system lies in its own voice.

A legitimate catch handles the error: retries, surfaces it to the caller, or fails the operation explicitly. A catch that only makes the failure invisible is theater.
**Example:**
```javascript
// Theater — any database error becomes a "successful" empty list
async function getUsers() {
  try {
    return await db.query('SELECT * FROM users');
  } catch (e) {
    console.log('db error', e);
    return [];  // Caller can't distinguish "no users" from "database is down"
  }
}
```

### Feature-Flag Graveyards
**Context:** Code behind feature flags, environment toggles, or build-time switches.
**Approach:** For every flag, ask:
- Is this flag **temporary** (gating a rollout, scheduled to flip and be removed) or **permanent** (permission scope, environment variance)?
- If temporary: does it have an owner, an expiration date, and a removal ticket? Without these, it's permanent by neglect.
- Is there code behind the flag that would be considered incomplete if the flag were always on?

Flag-gated incomplete code is still incomplete. The flag doesn't finish the work; it hides it.
**Example:**
```python
# Theater — the "new" path is half-finished; the flag makes it look planful
if feature_flags.is_enabled("new_billing"):
    return new_billing_calculate(invoice)  # doesn't handle refunds yet
else:
    return legacy_billing_calculate(invoice)
```

### Hardcoded Responses in Live Paths
**Context:** API endpoints, GraphQL resolvers, webhook handlers, service methods that real callers hit.
**Approach:** Scan for handlers that ignore their inputs and return fixed values. A handler that returns `{ success: true }` regardless of the request, or an endpoint that always returns the same payload, is a lie in the system's voice.

This pattern often starts as a scaffold during development and is forgotten. The signature suggests a dynamic response; the body provides a static one.
**Example:**
```typescript
// Theater — accepts any update, pretends it was saved
app.post('/api/users/:id', async (req, res) => {
  res.json({ id: req.params.id, updated: true });  // Never touched the database
});
```

### Comment-Coded Incompleteness
**Context:** Code whose comments describe future work the code doesn't yet do.
**Approach:** Search for phrases that admit incompleteness while claiming completion:
- `// will handle X later`
- `# TODO: actually implement this`
- `// placeholder until we decide`
- `// quick fix for now`
- Comments describing behavior the code doesn't actually exhibit

These comments are the author's way of telling you the code is theater. Listen to them.

## Output Format

Report findings in two tiers — aligned with how the Reviewer already tiers output:

### Blockers
Items that make the code unshippable. The code claims to do something it is not doing. Examples: a stubbed API handler, a test that passes without asserting, an error handler that makes real failures invisible. Each blocker must name the file, line, and specific theater pattern, and must be fixed before merging to main.

### Acknowledgments
Items that are acceptable only if explicitly owned. A feature flag gating incomplete work *can* ship, but only if the flag has an owner and a removal plan. A stubbed method *can* ship if it's clearly labeled as a stub and no caller treats it as real. Each acknowledgment must be either promoted to a blocker or have a linked ticket before merging.

Silence is not an acknowledgment. If a pattern is found and not called out as either a blocker or an acknowledgment, that's a review miss.

## Common Pitfalls
- **Confusing this with general code review.** General Reviewer passes check correctness, security, maintainability. This skill only asks "is the claim real?" Don't bloat the skill with generic concerns.
- **Accepting "we'll replace the mock later" without a ticket.** "Later" is a dialect of "never" when it's not tracked. Either block the merge or open the ticket and link it as an acknowledgment.
- **Missing tautology tests.** Coverage tools will report these as covered. The only way to catch them is to read the assertions.
- **Treating theater as style preference.** A silent-fail error handler isn't "different taste in error handling." It's a system that lies when things break. The distinction matters.
- **Stopping at stub count instead of caller assumptions.** A stub in isolation is a TODO. A stub called by code that assumes it works is a bug-in-waiting. Always trace the callers.
- **Running this pass too early.** If this runs on every review, it becomes noise. Save it for the pre-main gate; that's where theater survives the longest and costs the most.

## Dependencies
- Access to the diff or codebase being shipped
- Knowledge of which paths are production-intended vs. test-intended (helps the scan)
- The Reviewer's general code review should have completed first — this skill assumes upstream hygiene checks have passed

## Files in This Skill
- `SKILL.md` — This file (patterns, output format, anti-patterns for theater detection)
