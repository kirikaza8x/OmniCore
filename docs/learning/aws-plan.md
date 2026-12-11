# AWS certification plan (SAA-C03 chosen, now optional and later; full plan not written)

Owner's order (2026-12-10): AZ-900 first, then one AWS certification, then AI-200. **Owner's choice (2026-12-10): SAA-C03 (Solutions Architect Associate) first**, replacing the mentor's earlier CLF-C02 lean for a junior goal. Honest note: it is a mid-level exam, so it is heavier than a fundamentals exam; dates stay flexible. The full plan
still has to be written by the mentor (skills, drills, self-check) the way [ai200-plan.md](ai200-plan.md) is built, from the official exam guide.

**Update 2026-12-11 (owner):** people the owner asked say junior roles rarely go deep on SAA or AI certs and prefer hands-on experience, so this exam is optional and comes after practical projects. Do not write the full plan until the owner asks.

## Verified facts (2026-12-10)
- Current AWS exam guides ([exam guides page](https://docs.aws.amazon.com/aws-certification/latest/examguides/aws-certification-exam-guides.html)): Cloud Practitioner CLF-C02 (foundational), Developer Associate **DVA-C03**, Solutions Architect Associate SAA-C03, CloudOps Engineer Associate SOA-C03, AI Practitioner AIF-C01 (foundational). Price, duration and passing score: not verified; check the official pages.
- DVA-C03 replaced DVA-C02 on 2026-12-01 ([AWS Builder post](https://builder.aws.com/content/3LPYDxyYPTruvbLtV0ddsbeGZfk/dva-c02-vs-dva-c03-what-changes-in-aws-certified-developer-associate)); it adds AI-security and container topics (ECR, ECS, EKS, Fargate). A brand-new exam has little third-party practice material for the first months.
- Evidence from the owner's target companies (detailed career sheet, thin data): Azure is named in the sources of 11 of 18 rows, AWS in 4, always next to Azure. Azure depth matches the sheet better; an AWS cert is a valid second-cloud signal.

## Level (owner clarified 2026-12-10: the goal is a JUNIOR role, so a junior-level cert is enough)
Mentor view: for junior roles the entry-level cert is the fit. AWS counterpart of AZ-900 is **Cloud Practitioner CLF-C02**; an Associate exam is mid-level, an optional extra after landing a role. This revises the earlier lean towards SAA-C03. Not verified: what each target company actually asks for in junior postings.

## Options (mentor view, to be confirmed by the owner)
| Exam | Fit | Catch |
|---|---|---|
| SAA-C03 Solutions Architect Associate | broad, mature study material, widely recognised (not verified for Vietnam) | architecture-heavy: IAM, VPC and multi-AZ cannot be practised on an emulator |
| DVA-C03 Developer Associate | closest to the owner's developer work (SDK, Lambda, DynamoDB, deployment) | new since 2026-12-01, thin practice material for now |
| CLF-C02 Cloud Practitioner | mentor's lean for a junior goal, not chosen: cheap AWS equivalent of AZ-900 | a second fundamentals exam teaches less after AZ-900, so mostly a badge |

## Hands-on
- Local: the official AWS Emulator (profile `aws`, see [CLOUD-SIM.md](../../infra/docker/CLOUD-SIM.md#aws-emulator-optional)) covers API-level practice (S3, SQS, DynamoDB, Lambda were reported working; check AWS's fidelity report). It does not evaluate IAM or resource policies and keeps state in memory.
- Real account: needed for IAM, VPC, networking and billing behaviour. Free-tier and credit terms: not verified, check before creating the account.
