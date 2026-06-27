# Tests: copywriting

## Should trigger

### Landing pages
- "Write the hero section for our pricing page."
- "Draft a landing page for our AWS cost optimization tool."
- "Rewrite our homepage hero — current one isn't converting."
- "Write the H1 and sub-head for our new product launch page."
- "Draft the objection-handling section of our enterprise landing page."
- "Write a feature block for our auto-routing feature."
- "Draft the pricing page for our SaaS product with three tiers."
- "Write the long-form sales page for our $1,997 cohort program."

### Ads
- "Write 15 Google search ad headlines for our AWS keyword."
- "Draft a Meta ad targeting CTOs at 500-employee fintechs."
- "Write a LinkedIn sponsored content post about our new report."
- "Draft a 15-second TikTok ad script for our app."
- "Write an X promoted post about our launch."
- "Generate ad variants for our retargeting campaign."
- "Write the primary text for our Meta ad — needs to fit above 'See more'."
- "Draft 3 variants of our Google RSA description."

### Email
- "Draft a cold email to a CTO at a 500-person fintech."
- "Write a 5-touch outbound sequence for series-B founders."
- "Draft our welcome email for new free-trial users."
- "Write the activation email for users who haven't connected an integration."
- "Draft a win-back email for users who cancelled in the last 90 days."
- "Write 10 subject lines for our re-engagement email."
- "Draft a renewal reminder email."
- "Rewrite our trial-end-in-3-days email."
- "Generate variants of our cold email subject lines."

### Naming
- "Name this feature: an AI that drafts SQL from natural language."
- "Help me name my new SaaS company."
- "Generate 30 candidate names for our project-management tool."
- "Write a naming brief for our new product line."
- "Score these tagline candidates."
- "Write 10 tagline candidates for our brand."
- "Help me name this feature with something distinctive."

### Microcopy / UX writing
- "Rewrite this CTA: 'Submit'."
- "Write the empty state copy for our projects screen."
- "Draft the error message for a 403 access denied."
- "Write microcopy for our destructive delete modal."
- "Rewrite our onboarding tooltips."
- "Draft the form labels and validation errors for our signup flow."
- "Write the success toast for 'Invite sent'."

### Case studies & PR
- "Write a case study for our customer Stripe."
- "Draft a press release announcing our Series B."
- "Write a 1,500-word case study from these customer interview notes."
- "Draft the product-launch press release."
- "Write a one-page customer story."

### Other
- "Write the app store listing for our iOS app."
- "Draft the App Store subtitle and keywords."
- "Write meta titles and descriptions for our top 10 pages."
- "Write the about page hero for our company site."
- "Help me mine voice-of-customer phrases from these reviews."
- "Generate variants of our website CTA."

## Should NOT trigger

### → product-strategy
- "Define our positioning vs Notion." → use `product-strategy`
- "What's our ICP for this product?" → use `product-strategy`
- "Help me write our value proposition." → use `product-strategy`
- "Design our pricing strategy and tier structure." → use `product-strategy`
- "Write our company vision and OKRs for next quarter." → use `product-strategy`
- "Should we build this feature?" → use `product-strategy`

### → market-research
- "Test which of these 3 headlines converts better." → use `market-research`
- "Design an A/B test for our CTAs." → use `market-research`
- "Run a concept test for our new product idea." → use `market-research`
- "Design a brand tracker survey." → use `market-research`
- "Mine customer reviews for jobs-to-be-done." → use `market-research` (or use `voc-extract.py` here for the mining step)
- "Design a Van Westendorp pricing study." → use `market-research`

### → humanizer
- "Humanize this blog post." → use `humanizer`
- "This article reads as AI-generated, fix it." → use `humanizer`
- "Remove the AI tells from this draft." → use `humanizer`
- "Edit this essay to sound more human." → use `humanizer`

### → internal-comms
- "Write a weekly status update for the team." → use `internal-comms`
- "Draft an all-hands prep doc." → use `internal-comms`
- "Write an internal launch announcement." → use `internal-comms`
- "Draft an incident report." → use `internal-comms`
- "Write the company newsletter." → use `internal-comms`
- "Draft the leadership update for Q3." → use `internal-comms`

### → product-backlog
- "Write the PRD for our new pricing page feature." → use `product-backlog`
- "Draft user stories for the new authentication flow." → use `product-backlog`
- "Write acceptance criteria for this feature." → use `product-backlog`
- "Break this epic into smaller stories." → use `product-backlog`

### → brand-guidelines
- "Design the visual identity for our launch." → use `brand-guidelines` (visual)
- "Pick brand colors for our new sub-brand." → use `brand-guidelines`
- "Apply Anthropic brand to this slide deck." → use `brand-guidelines`

### → doc-coauthoring
- "Help me write a technical specification." → use `doc-coauthoring`
- "Co-author a decision doc with me." → use `doc-coauthoring`
- "Write a complete project proposal." → use `doc-coauthoring`

### Out of scope (no skill in repo)
- "Write a 3,000-word SEO article on AWS cost optimization." → out of repo (use a content-writing tool)
- "Run a full technical SEO audit." → out of repo
- "Plan our paid media budget across 6 channels." → out of repo
- "Set up email automation flows in HubSpot." → out of repo (this skill writes the copy; ops sets up the flow)
- "Code the landing page in React." → engineering
- "Generate ad creative images." → out of repo
- "Run our social media account." → out of repo
- "Translate our website into Spanish." → use a localization service; this skill covers when to translate vs transcreate
