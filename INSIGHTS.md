# Walt Disney World — Executive Operations & Dynamic Pricing Insights

This document translates the live metrics from `theme_park.pbix` and the underlying DuckDB/dbt marts (`mart_park_operations` and `mart_ride_pricing_reliability`) into root-cause operational and pricing findings for park leadership and revenue teams.

---

## 1. Snapshot Baseline (Dashboard Reference Point)
- **Active Outages:** `2` (*Country Bear Musical Jamboree* at Magic Kingdom; *Test Track* at EPCOT)[cite: 6, 8]
- **Resort-Wide Avg Standby Wait:** `28 min`[cite: 1, 7]
- **Avg Paid Lightning Lane Price:** `$21.40` (`$21,4` raw display)[cite: 1, 7]
- **Avg Cost per 10 Minutes Saved:** `$3.84` (`$3,838` raw display)[cite: 1, 7]
- **Orlando Weather Context:** `24°C`[cite: 1, 7]

---

## 2. Core "Why" Findings (Root-Cause Analysis)

### A. Paid-Ride Reliability vs. Guest-Recovery Exposure (*Star Wars: Rise of the Resistance*)
- **What the dashboard shows:** Priced at **$24.00** (just below its **$25.00** ceiling, `+0.50%` vs. `$23.88` typical) while logging **107 outages** over 90 days, **89.0% availability**, and the longest average outage duration among paid headliners[cite: 1, 5, 7].
- **Why it is happening:** High-complexity trackless/multi-system attractions suffer more frequent and longer technical resets than traditional ride systems[cite: 5, 7].
- **Business impact & action:** Every mid-day stop on a $24 paid attraction triggers immediate guest-recovery costs (Multi-Experience Lightning Lane passes, guest-relations escalation, and perceived value erosion). Operations teams should prioritize morning pre-opening diagnostics and proactive capacity buffers during peak afternoon windows.

### B. Dynamic Surge Capture vs. Uncaptured Pricing Headroom (*TRON* vs. *Cosmic Rewind*)
- **What the dashboard shows:**
  - *TRON Lightcycle / Run* is priced at its **$25.00** maximum (**+12.46%** above its `$22.23` typical price) during a **65-minute** live standby wait, with an optimal booking window around **3 PM**[cite: 1, 7].
  - *Guardians of the Galaxy: Cosmic Rewind* carries a **90-minute** live standby wait at **$22.00** (only **+2.33%** above its `$21.50` typical price, `$25.00` max)[cite: 1, 7].
- **Why it is happening:** *TRON* is actively pricing into afternoon surge willingness-to-pay, whereas *Cosmic Rewind* maintains heavy physical queue demand with conservative price movement relative to its typical baseline[cite: 1, 7].
- **Business impact & action:** Pricing analysts can test moderate afternoon tier increases on *Cosmic Rewind* when standby exceeds 75+ minutes, while monitoring *TRON* conversion rates at its $25 ceiling.

### C. Broad Park Crowd Pressure vs. Single-Attraction Bottlenecks (*Magic Kingdom* vs. *EPCOT*)
- **What the dashboard shows:**
  - **EPCOT:** `90 min` peak standby vs. `31 min` park-wide average standby[cite: 1, 7].
  - **Magic Kingdom:** `65 min` peak standby vs. `27 min` park-wide average standby, alongside *Seven Dwarfs Mine Train* surging **+24.91%** above its `$14.41` typical price (**$18.00** current)[cite: 1, 7].
  - **Hollywood Studios & Animal Kingdom:** `50 min` peak / `35 min` avg and `45 min` peak / `20 min` avg respectively[cite: 1, 7].
- **Why it is happening:** A wide gap between peak and average wait (EPCOT) points to demand concentrating heavily on one flagship headliner (*Cosmic Rewind*), whereas elevated surge markups across family/thrill rides in Magic Kingdom indicate broad afternoon crowd compression[cite: 1, 7].
- **Business impact & action:** Single-bottleneck parks benefit from targeted virtual-queue/boarding-group pacing and nearby entertainment dispersion, while broad-pressure parks require dynamic Lightning Lane inventory throttling across mid-tier rides.

### D. Real-Time Outage Accountability (*Live Outages Now*)
- **What the dashboard shows:** Pairing the top-level `Active Outages: 2` KPI with the `Live Outages Now` table immediately surfaces *Country Bear Musical Jamboree* (Magic Kingdom) and *Test Track* (EPCOT)[cite: 5, 6, 8].
- **Why it matters:** Duty managers do not need to drill into raw logs to see which parks are absorbing displaced guests in real time.

---

## 3. Stakeholder Decision Matrix

| Audience | Key Question Answered | Primary Visuals Used |
| :--- | :--- | :--- |
| **Park Operations Directors** | Which high-value rides pose the greatest downtime and guest-recovery risk? | *90-Day Outage Count & Availability %*, *Avg Outage Duration (Min)*, *Live Outages Now*[cite: 7] |
| **Revenue & Pricing Analysts** | Where are dynamic prices lagging behind live standby demand or hitting ceilings? | *Lightning Lane Value Matrix*, *Dynamic Pricing Band & Best Booking Windows*[cite: 7] |
| **Duty Managers** | Which parks are experiencing broad queue load vs. isolated bottlenecks right now? | *Park Queue Load: Peak vs. Average Standby*, Top KPI Strip[cite: 7] |
