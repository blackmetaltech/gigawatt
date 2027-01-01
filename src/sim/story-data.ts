import type { Chapter, Dilemma, RivalProfile, CustomerVoice } from './story-types';

export const CHAPTERS: Chapter[] = [
  {
    year: 2021,
    title: 'The Shortage Year',
    text: 'You start the year with a half-empty air-cooled hall and a stack of delayed purchase orders. Between crypto miners and the pandemic supply crunch, every GPU on the market is backordered by quarters. Hyperscalers are locking up allocations you cannot afford yet, so you build out one rack at a time.',
  },
  {
    year: 2022,
    title: 'The Long Queue',
    text: 'The flagship next-gen GPU gets announced, and suddenly every customer wants to know when you will have racks ready. Interest rates jump, big clouds pause some capex, and buyers start demanding multi-year uptime commitments instead of ad-hoc rentals.',
  },
  {
    year: 2023,
    title: 'The Gold Rush',
    text: 'Chatbots go mainstream overnight and every enterprise suddenly needs an AI budget. Demand outruns transformers, switchgear, and InfiniBand cables all at once. Lead times stretch past a year — right now, having live racks on the floor is worth more than any sales pitch.',
  },
  {
    year: 2024,
    title: 'Liquid or Die',
    text: 'New racks push past 100 kW and air cooling hits a hard wall. Serious builds now require direct-to-chip cold plates, coolant distribution units, and a facilities crew who know plumbing as well as electrical. Anyone who skipped liquid cooling is scrambling for retrofits.',
  },
  {
    year: 2025,
    title: 'The Gigawatt Era',
    text: 'New campuses are sized in hundreds of megawatts, and grid interconnects are the real bottleneck. Sovereign funds show up looking for huge dedicated clusters. Mid-year, an efficiency breakthrough briefly panics the market over token margins, but inference demand climbs right back by autumn.',
  },
  {
    year: 2026,
    title: 'Waiting on Wires',
    text: 'Another GPU generation ships while utility interconnect queues stretch out for years. Power purchase agreements trade at a premium, and everyone is pitching behind-the-meter gas turbines or nuclear co-location. If you already have energized megawatts, you set the price.',
  },
  {
    year: 2027,
    title: 'The Price Question',
    text: 'Token prices drop faster than power costs, and two-year-old GPUs flood the resale market at steep discounts. Your board wants to know if margins have peaked, customers are pushing for rate cuts, and efficiency matters more than raw hype.',
  },
  {
    year: 2028,
    title: 'The Last January',
    text: 'The final year of your plan opens with consolidation across the industry. Struggling operators are shutting down or selling off leases while hyperscalers and sovereign funds buy up energized sites. You have twelve months left to finish strong.',
  },
];

export const DILEMMAS: Dilemma[] = [
  {
    id: 'prepaid-exclusivity',
    fromYear: 2021,
    toYear: 2023,
    title: 'The Prepayment',
    text: 'A fast-growing AI lab offers to prepay a full year of cluster capacity in cash this week if you give them exclusive rights to those racks. The cash would cover your hiring plan and buy breathing room, but it locks out other bidders for twelve months.',
    choices: [
      {
        label: 'Take the prepay',
        outcome: 'You took the wire the same afternoon and reserved the racks for them. Three other prospects walked away, but payroll was covered for the year.',
        effect: { cash: 4200000, rep: -2 },
      },
      {
        label: 'Stay open to all',
        outcome: 'You turned down the exclusivity and split the racks across six smaller tenants at higher blended rates. One of those smaller startups grew into a major anchor customer.',
        effect: { rep: 3 },
      },
    ],
  },
  {
    id: 'supplier-early-allocation',
    fromYear: 2021,
    toYear: 2024,
    title: 'Off-the-Books Allocation',
    text: 'A regional distributor rep calls with an offer: several crates of backordered GPUs ahead of the public queue in exchange for an upfront "services retainer." Your ops team has been cannibalizing spares just to keep current builds on schedule.',
    choices: [
      {
        label: 'Pay the fee',
        outcome: 'The crates showed up two quarters early and unblocked your build schedule. The fee hurt, and your auditors later flagged the retainer as hard to justify.',
        effect: { cash: -2500000, rep: -1 },
      },
      {
        label: 'Queue like everyone',
        outcome: 'You stayed in the standard queue and passed on the side deal. Delivery slipped two quarters, though the distributor later gave you a clean volume discount on your next order.',
        effect: { rep: 2 },
      },
    ],
  },
  {
    id: 'hydro-ppa',
    fromYear: 2023,
    toYear: 2026,
    title: 'Twenty-Year Hydro Deal',
    text: 'A regional hydro utility offers a 20-year power purchase agreement at a rock-bottom fixed rate if you commit to a valley site. The transmission line takes two years to energize, while your current utility hikes rates every winter.',
    choices: [
      {
        label: 'Sign the long deal',
        outcome: 'You locked in the 20-year rate. You had to eat carrying costs while waiting for the line to energize, but once it went live your power bill stopped being a headache.',
        effect: { cash: -1000000, rep: 1, utility: 0.9 },
      },
      {
        label: 'Keep flexibility',
        outcome: 'You passed on the lock-in and renewed a shorter utility deal to keep cash flexible. Winter rate hikes stung, but you kept your balance sheet light.',
        effect: { utility: 1.05 },
      },
    ],
  },
  {
    id: 'viral-spike',
    fromYear: 2022,
    toYear: 2025,
    title: 'The Viral Tuesday',
    text: 'A model hosted by your tenants goes viral on Tuesday and inference traffic triples overnight. You have spare spot capacity to soak it up if you hike prices hard, while a rival sales team is already cold-calling your stressed customers.',
    choices: [
      {
        label: 'Reprice hard',
        outcome: 'You jacked up spot rates during the spike and paid off a construction loan in one billing cycle. Two tenants left for a rival and vented about it online.',
        effect: { cash: 3500000, rep: -4 },
      },
      {
        label: 'Hold rates',
        outcome: 'You held your pricing steady and let tenants absorb the surge on your hardware. Rival poachers got nowhere, and churn stayed at zero all quarter.',
        effect: { cash: -500000, rep: 4 },
      },
    ],
  },
  {
    id: 'fire-marshal',
    fromYear: 2021,
    toYear: 2022,
    title: 'The Fire Marshal',
    text: 'The local fire marshal shows up unannounced and flags your hot-aisle cable trays, sprinkler clearance, and a cramped battery cabinet. Fixing it right costs real money; filing for a temporary variance buys time for a lot less.',
    choices: [
      {
        label: 'Fix it properly',
        outcome: 'You paid to reroute the trays and clear the sprinkler lines. The reinspection passed cleanly, and the marshal gave your crew a solid checklist for future halls.',
        effect: { cash: -2200000, rep: 2 },
      },
      {
        label: 'Sign the variance',
        outcome: 'You got the temporary variance and stayed online through peak season. A smoldering cable tray in October proved he had a point, though the suppression system caught it in time.',
        effect: { cash: -200000, rep: -2 },
      },
    ],
  },
  {
    id: 'poaching-offer',
    fromYear: 2022,
    toYear: 2025,
    title: 'The Counteroffer',
    text: 'Your senior reliability engineer — the only person who knows every UPS phase and wrote your failover scripts — tells you a rival offered him a 40% raise and a Principal title. He likes working here, but that is a big jump.',
    choices: [
      {
        label: 'Match most of it',
        outcome: 'You matched most of the offer and funded his failover automation properly. He stayed, cleaned up the runbooks, and trained two junior engineers who saved you during a Saturday outage.',
        effect: { cash: -900000, rep: 1, staff: 1 },
      },
      {
        label: 'Wish him well',
        outcome: 'You wished him luck and let him go. Failover hiccuped once during a firmware update, and the junior engineer who dug you out earned the promotion herself.',
        effect: { rep: 1, staff: -1 },
      },
    ],
  },
  {
    id: 'data-residency',
    fromYear: 2023,
    toYear: 2026,
    title: 'The Residency Letter',
    text: 'A regulator sends a formal inquiry asking whether tenant data ever crosses regional borders during failover. The engineer who built your replication left a year ago. Rebuilding it in-region takes a quarter of engineering work; fighting the interpretation with lawyers is cheaper up front.',
    choices: [
      {
        label: 'Rebuild in-region',
        outcome: 'You re-architected replication to stay strictly in-region and sent the regulator clean documentation. Two compliance-heavy tenants expanded their contracts afterward.',
        effect: { cash: -1800000, rep: 3 },
      },
      {
        label: 'Argue the wording',
        outcome: 'Your legal team argued that ephemeral failover buffers do not count as storage, and the regulator settled for a guidance note. You saved cash, though enterprise buyers asked tougher questions.',
        effect: { cash: -300000, rep: -1 },
      },
    ],
  },
  {
    id: 'crypto-miner-lease',
    fromYear: 2021,
    toYear: 2023,
    title: 'The Miner Offer',
    text: 'A crypto mining shop offers to rent your idle capacity through a slow quarter, paying monthly up front with zero SLA demands. Their hardware is loud and rough on power supplies, but your creditors want to see revenue.',
    choices: [
      {
        label: 'Lease the racks',
        outcome: 'The miners covered two quarters of fixed overhead. When AI demand snapped back early, getting them out of the cages took a month of legal wrangling.',
        effect: { cash: 2400000, rep: -2 },
      },
      {
        label: 'Keep them staged',
        outcome: 'You kept the racks clean and staged for AI tenants. The slump ended sooner than expected, and you were the only shop ready to deliver when a big contract hit.',
        effect: { cash: -800000, rep: 2 },
      },
    ],
  },
  {
    id: 'heatwave-curtailment',
    fromYear: 2024,
    toYear: 2027,
    title: 'Four Hours of Dark',
    text: 'A brutal heat wave hits and the grid operator asks you to shed a third of your load for four hours to keep the county out of rolling brownouts. Your tenants are 60 hours into an 80-hour training run, but the utility hints at better tariff rates if you cooperate.',
    choices: [
      {
        label: 'Curtail willingly',
        outcome: 'You checkpointed the training jobs and dropped load for four hours. The county avoided blackouts, and the utility rewarded you with a lower rate at your December tariff review.',
        effect: { cash: 600000, rep: 3, utility: 0.96 },
      },
      {
        label: 'Run through it',
        outcome: 'You kept the cluster running and finished the jobs on time while the town dimmed its streetlights. The utility did not forget when your next summer rate letter arrived.',
        effect: { cash: 1800000, rep: -2, utility: 1.07 },
      },
    ],
  },
  {
    id: 'sketchy-cash-buyer',
    fromYear: 2022,
    toYear: 2024,
    title: 'The Cash Buyer',
    text: 'A shell company with a PO box and a clean wire transfer wants two full pods prepaid for two years — no site visit, no references, and vague answers about what they actually run. Meanwhile, your billing team is chasing three normal customers for overdue invoices.',
    choices: [
      {
        label: 'Take the money',
        outcome: 'The wire cleared and they were your quietest tenant for six months. Then their funding dried up overnight and you got the racks back intact, with a few awkward audit questions.',
        effect: { cash: 3800000, rep: -2 },
      },
      {
        label: 'Demand references',
        outcome: 'You asked for standard KYC references and they vanished by Friday. Two weeks later the same shell company showed up in a news story about a rival outage.',
        effect: { rep: 3 },
      },
    ],
  },
  {
    id: 'pilot-rack',
    fromYear: 2021,
    toYear: 2024,
    title: 'The Pilot Rack',
    text: 'A hardware vendor offers a free six-month pilot rack. The silicon is legitimately fast, but the management firmware streams detailed telemetry back to the vendor. Facilities wants to try it; security hates the contract language.',
    choices: [
      {
        label: 'Accept the pilot',
        outcome: 'The pilot rack beat your existing fleet on perf-per-watt, and the conversion discount was solid. You never did manage to negotiate out the telemetry clause, though.',
        effect: { cash: 500000, rep: 1 },
      },
      {
        label: 'Send it back',
        outcome: 'You declined the freebie and bought the same hardware later through a normal bid with clean terms. Your security lead published a write-up that enterprise buyers loved.',
        effect: { rep: 2 },
      },
    ],
  },
  {
    id: 'chiller-noise',
    fromYear: 2023,
    toYear: 2026,
    title: 'The Noise Complaint',
    text: 'Neighbors across the road collected forty signatures complaining about the low hum from your roof chillers at night. A council member wants acoustic walls; you need their rezoning vote this spring to build Hall 2.',
    choices: [
      {
        label: 'Fund the barriers',
        outcome: 'You installed sound barriers and eased nighttime fan curves. At the spring rezoning hearing, the council backed your expansion with almost zero pushback.',
        effect: { cash: -1600000, rep: 3 },
      },
      {
        label: 'Contest the complaint',
        outcome: 'Your lawyers leaned on industrial zoning rules and killed the complaint in committee. The permit still squeaked through, but local press hammered you and two local hires turned down offers.',
        effect: { cash: -200000, rep: -2 },
      },
    ],
  },
  {
    id: 'price-fixing',
    fromYear: 2025,
    toYear: 2028,
    title: 'The Understanding',
    text: 'Over lunch, a rival VP suggests an informal truce: hold list prices steady together and keep idle capacity off the spot market during soft quarters. He calls it market discipline; your lawyer would call it illegal price-fixing.',
    choices: [
      {
        label: 'Shake on it',
        outcome: 'Margins jumped for two quarters while prices moved in lockstep. Then a DOJ subpoena landed in Q3 and cost you dearly in reputation and legal fees.',
        effect: { cash: 4500000, rep: -8 },
      },
      {
        label: 'Walk out',
        outcome: 'You walked out, called your counsel, and reported the meeting to regulators. The interviews were miserable, but you came out clean and gained serious credibility with enterprise buyers.',
        effect: { rep: 5 },
      },
    ],
  },
  {
    id: 'acquihire-ops',
    fromYear: 2025,
    toYear: 2028,
    title: 'The Ops Sale',
    text: 'A rival wants to buy out your entire operations unit — lead, techs, runbooks, and spares — in an acquihire deal. The payout would wipe out your debt, but you lose the crew who actually know your breakers, plus a two-year regional non-hire clause.',
    choices: [
      {
        label: 'Sell the unit',
        outcome: 'The payout cleaned up your balance sheet, and the ops crew moved over with their runbooks. Rebuilding operations with contractors cost twice as much and never felt quite as tight.',
        effect: { cash: 5500000, rep: -1, staff: -2 },
      },
      {
        label: 'Refuse and retain',
        outcome: 'You turned down the offer, promoted from within, and handed out retention bonuses. The team carried you through a nasty firmware bug that would have wrecked a contractor crew.',
        effect: { cash: -400000, rep: 4, staff: 1 },
      },
    ],
  },
];

export const RIVALS: RivalProfile[] = [
  {
    id: 'hyperion',
    name: 'Hyperion Cloud',
    bio: 'A massive hyperscaler — slow to pivot, endless capital, and ruthless on long-term scale.',
    moves: [
      '{rival} broke ground on another dozen campuses; most will ship two years late and still dominate the region.',
      '{rival} slashed GPU pricing across an entire region, forcing everyone else to scramble.',
      '{rival} hired forty capacity planners in a single week.',
      '{rival} locked up a multi-gigawatt supply deal, pushing smaller buyers further down the vendor queue.',
      '{rival} suffered a four-hour regional outage and published a 12-page post-mortem.',
      '{rival} shifted a flagship build to in-house silicon, canceling enough orders to move supplier stock.',
    ],
    reactsToYou: [
      '{rival} added your company to their quarterly competitive slide deck.',
      '{rival} quietly matched your headline GPU rates in two regions.',
      '{rival} sent over a polite partnership inquiry that sounded a lot like an acquisition feeler.',
      '{rival} told the press that scale is all that matters, while citing an uptime number suspiciously close to yours.',
    ],
  },
  {
    id: 'nimbus',
    name: 'Nimbus Compute',
    bio: 'A flashy neocloud running on aggressive debt, big discounts, and loud marketing.',
    moves: [
      '{rival} announced three new regions and a pricing table that has analysts questioning their math.',
      '{rival} undercut market rates again with a big blog post about "democratizing compute."',
      '{rival} poached an entire cluster engineering team from a competitor with big equity packages.',
      '{rival} picked up grey-market GPUs from a broker nobody else would touch.',
      '{rival} went down for a full day after a cooling failure and livestreamed the recovery.',
      '{rival} pivoted from bare metal to inference hosting, then fine-tuning, then back to bare metal in one quarter.',
    ],
    reactsToYou: [
      '{rival} screenshotted your pricing page, undercut it by a dollar, and tagged you on social media.',
      '{rival} copied your liquid-cooling floor layout for their newest hall.',
      '{rival} started aggressively recruiting your ops engineers on LinkedIn.',
      '{rival} called your margins unsustainable in a podcast interview.',
    ],
  },
  {
    id: 'atlas',
    name: 'Atlas Sovereign AI',
    bio: 'A state-backed sovereign cloud with deep pockets, long timelines, and heavy political backing.',
    moves: [
      '{rival} cut the ribbon on a new campus with plenty of press coverage and very few audited capacity numbers.',
      '{rival} underbid every commercial operator in a national tender.',
      '{rival} recruited returning diaspora engineers with generous packages and fast-tracked visas.',
      '{rival} signed a joint model-training pact with a neighboring government.',
      '{rival} suffered a nine-hour outage and labeled it scheduled maintenance afterward.',
      '{rival} expanded into hosting the entire national digital registry.',
    ],
    reactsToYou: [
      '{rival} cited your uptime stats in a policy white paper arguing for tighter local regulation.',
      '{rival} copied your pricing tiers and surcharge structure almost word for word.',
      '{rival} invited your execs to an advisory summit to feel out your expansion plans.',
      '{rival} criticized foreign cloud operators in a speech delivered right down the road from your campus.',
    ],
  },
];

export const VOICES: CustomerVoice[] = [
  { customer: 'Stealth Labs', renews: 'Renewing. Please ignore our utilization spikes until Friday, we are debugging a training loop.', leaves: 'Pivoting the company. Canceling our cluster, thanks for the run.' },
  { customer: 'Glyph AI', renews: 'Renewed! Our GPU spend finally fits cleanly inside our Series B budget.', leaves: 'We got acquired and they are moving us onto their parent cloud. Sorry!' },
  { customer: 'Peregrine Models', renews: 'Renewing. Our last pre-training run finished in nine days here instead of a month.', leaves: 'Board wants multi-cloud diversification. Moving workloads out this quarter.' },
  { customer: 'Otter Systems', renews: 'Renewal signed. Your ops crew fixed our fabric config at 2 AM — easy decision.', leaves: 'Finance decided to buy our own racks. Wish us luck.' },
  { customer: 'VectorForge', renews: 'Renewed. Invoices actually matched our forecast every single month.', leaves: 'Found reserved capacity 4% cheaper elsewhere. We will definitely miss your uptime.' },
  { customer: 'MIT LIDS', renews: 'Renewed. The grant extension came through and throughput has been rock solid.', leaves: 'Grant cycle wrapped up, heading back to the departmental cluster.' },
  { customer: 'Flatiron Institute', renews: 'Renewed via standard procurement. Simulation throughput met every target.', leaves: 'Our compute allocation shifted to a national lab facility. Please archive our data.' },
  { customer: 'CERN OpenLab', renews: 'Renewed. The data challenges ran right on schedule.', leaves: 'Budget consolidation — moving our open-source stack back to member institutes.' },
  { customer: 'RIKEN AICS', renews: 'Renewal approved. Performance per watt met committee targets.', leaves: 'Fiscal year closed external allocations. Thank you for the support.' },
  { customer: 'Turing Institute', renews: 'Renewed. Our reproducibility report highlighted your cluster stability.', leaves: 'A partner university offered matched capacity at no cost.' },
  { customer: 'Acme Retail Media', renews: 'Renewed via PO 88231. Uptime hit SLA and billing was clean.', leaves: 'Consolidating vendors after our Q3 review. Closing out the contract.' },
  { customer: 'Helios Bank', renews: 'Renewed after risk committee sign-off. Cleanest audit responses we got all year.', leaves: 'Regulator requires strict in-region hosting. Terminating under clause 14.2.' },
  { customer: 'Nordwind Auto', renews: 'Renewal executed. Crash-sim queue latency finally hit engineering targets.', leaves: 'Procurement went with a bundled cloud contract.' },
  { customer: 'MedSyn Pharma', renews: 'Renewed. Our trial workload finished ahead of schedule and passed compliance.', leaves: 'Consolidating workloads with a GxP-certified provider.' },
  { customer: 'Skyline Telecom', renews: 'Renewed. Interconnect billing was accurate down to the cent.', leaves: 'Network reorg means we are winding down this contract. Please retain logs.' },
  { customer: 'EU Sovereign Cloud', renews: 'Framework agreement extended. Compliance docs passed review.', leaves: 'Data-residency review wrapped up; we will not be renewing.' },
  { customer: 'Emirates AI Council', renews: 'Renewal approved. Latency improvements were well received.', leaves: 'National capacity directive requires consolidating onto domestic sites.' },
  { customer: 'Nippon AI Grid', renews: 'Renewal confirmed. Thanks for the clean disaster-recovery drill.', leaves: 'The consortium selected a domestic operator for the next phase.' },
  { customer: 'Sovereign Tech Fund', renews: 'Renewed. Portfolio companies are seeing solid utilization and fewer tickets.', leaves: 'Redirecting portfolio compute to a strategic partner.' },
];
