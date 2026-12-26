# Does Competition Lower Cost?

You'd think more companies bidding on a government contract would keep the price from climbing later. I pulled federal construction contracts to see if that's true.

I looked at **345 General Services Administration (GSA) construction contracts** that started between October 2017 and September 2020, and measured how much each one grew from the original award to the final amount.

Project for Predictive Analytics and Business Forecasting, MS in Data Science, St. John's University, Fall 2026.

![Cost growth by number of offers](figures/cost_growth_by_offers.png)

## What I found

**1. More bidders didn't mean less cost growth.** Each extra offer went with 0.9 points less growth, but that's too small and too noisy to count (p = 0.32). I found no clear effect.

**2. Most of these contracts never had competition.** 244 of the 345 had one offer, and 215 of those were awarded directly to a small business under the federal 8(a) program. One offer usually meant nobody else was asked, not that nobody else wanted it.

**3. The typical contract grew about 9%.** The average is higher, about 21%, because a few contracts grew a lot.

**4. My strongest variable has a problem.** The full model explains 11% of the differences, and almost all of that is contract length. But I only have the final end date, and a contract that gets more work also gets longer. So length is partly a result of the growth, not a cause. Take it out and the model explains less than 1%.

![Cost growth by contract length](figures/cost_growth_by_length.png)

## How it works

1. **Data:** one row per contract from USAspending.gov, with an original award of at least $500,000 and finished by June 2025.
2. **Clean:** I dropped 9 contracts that grew more than 200%. Most of them awarded the design first and added construction later, which is a second award and not an overrun.
3. **Explore:** histograms, scatterplots and correlation.
4. **Model:** linear regression, then a GAM to look for curves. The GAM explained 16%.
5. **Check:** I ran it again without contract length and with different cutoffs.

## What this can't tell you

- It doesn't prove competition doesn't matter. With 71% of contracts at one offer, a small effect would be hard to see.
- The answer moves with the cutoff. If I only keep contracts that grew 50% or less, more offers go with slightly *more* growth (p = 0.045). No cutoff I tried shows competition clearly helping.
- Three of the 9 contracts I dropped were just over the 200% line and could be real overruns.
- Growth isn't always waste. Sometimes the agency asked for more work.

If I did it again, I'd use the planned length from the day of the award and only compare contracts that were open to bids.

## What's in here

| Path | What it is |
|---|---|
| `contract_cost_growth.R` | The full analysis |
| `results.txt` | What the script prints |
| `make_figures.R` | Makes the charts on this page |
| `data/gsaConstructionContracts.xlsx` | The data, with a data dictionary and sources |

## Run it yourself

Open the folder in R or RStudio:

```r
install.packages(c("readxl", "lmtest", "gam"))
source("contract_cost_growth.R", echo = TRUE)
source("make_figures.R")
```

## Data source

[USAspending.gov](https://www.usaspending.gov), pulled December 6, 2026.

**Adam Nash** | [github.com/naaash03](https://github.com/naaash03)
