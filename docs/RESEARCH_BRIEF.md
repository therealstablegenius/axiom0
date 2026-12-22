# AXIOM0: research brief

**Howard Rice** · Version 0.6.0 · therealhowardrice@gmail.com

## The problem
Public decisions are often made from records that are late, partial or in conflict. Most software either hides the gap or
fills it with a confident answer. AXIOM0 keeps the gap visible: what is known, who said it, what contradicts it, and what a
person still has to check.

## What it does today
- Keeps every version of a source document, with content hashes.
- Refuses a quotation that isn't in the version it cites.
- Separates occurrences, hypotheses, supporting evidence and contrary evidence. Only a person can verify.
- Flags unusual spikes in service requests by area, never by person.
- Signs each action into a hash-chained ledger that can be checked on the same machine.
- Drafts answers with an optional local language model that may cite only supplied sources. Nothing goes to a cloud model.

## What has been shown
27 automated tests pass, and the package builds and installs in a clean environment. All bundled data is simulated.

## What has not been shown
No study has measured accuracy, usefulness or time saved. It hasn't been tested on live city data, independently reviewed for
security, or compared with other tools. A matching quotation doesn't prove a claim is true, and a person who controls the whole
computer could roll back both the ledger and its key.

## Questions worth studying together
1. Do visible evidence labels change how staff judge an incomplete record?
2. How often does the quotation check catch false citations from a local model, and what does it miss?
3. How do the area alerts compare with a simple seasonal baseline on public 311 data?
4. Can an outsider use the ledger to reconstruct why a decision was made?

## What a partner would bring
An open dataset, a study design and ethics review where people are involved. Questions 2 and 3 need no private data.

*Independent work. Not a City of Kansas City, Missouri product, and no city endorsement is implied.*
