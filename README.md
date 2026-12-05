# Maji-Ndogo-Water-Crisis-Project
End-to-end SQL data cleaning, exploration, and infrastructure prioritization analysis resolving the Maji Ndogo national water crisis. Uses MySQL (joins, CTEs, and window functions) to audit water quality, uncover survey discrepancies, analyze queue bottlenecks, and track repair interventions.
## Key Findings & Analytical Insights

### 1. Rural Water Access & Infrastructure Deficit
* **Rural Vulnerability:** Rural communities account for the majority of the underserved population, relying heavily on shared, untreated, or unreliable water sources (such as rivers and broken municipal taps) compared to urban centers.
* **Shared Tap Bottlenecks:** Shared taps serve the highest concentration of citizens per source, meaning single-point infrastructure failures immediately disrupt water access for thousands of residents.

### 2. Queue Peaks & Temporal Demand Patterns
* **Peak Congestion Windows:** Queue times spike sharply during early morning hours (**06:00–09:00**) and late afternoons (**16:00–19:00**) as residents collect water before and after daily work routines.
* **Weekend Surges:** Saturdays exhibit the longest average wait times across the week, driven by increased household water demand for laundry and weekly chores.

### 3. Well Contamination & Water Quality Risks
* **Widespread Groundwater Pollution:** Out of the surveyed wells, only a small fraction tested completely clean; the vast majority suffer from either **biological contamination** (pathogens/bacteria) or **chemical pollution** (industrial/agricultural runoff).
* **Data Integrity & Audit Corrections:** Cross-referencing field logs against lab turbidity and pollutant metrics uncovered misclassified records where wells labeled "Clean" actually exceeded safe biological thresholds—requiring immediate reclassification to prioritize UV and RO filtration upgrades.
