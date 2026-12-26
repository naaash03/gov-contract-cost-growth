########################################################################
# BUA Term Paper
# Does Competition Lower Cost? The Effect of Number of Offers on
# Government Contract Cost Growth
#
# Data: USAspending.gov, GSA construction contracts (NAICS 23) that
#       started FY2018 to FY2020 and are finished. One row per contract.
# DV:   cost growth = percent increase from the original award to the
#       final obligated value
########################################################################

# 1. import data (run this from the project folder)
library(readxl)
gsaK <- read_excel("data/gsaConstructionContracts.xlsx",
                   sheet = "contracts")
if (interactive()) View(gsaK)

########################################################################
# 2. Prelims
gcdf <- gsaK                     # keep a copy
dim(gcdf)
names(gcdf)
data.class(gcdf)                 # tbl is not good
gcdf <- as.data.frame(gcdf)
data.class(gcdf)                 # data.frame is good

# make the variables
gcdf$costGrowth   <- (gcdf$finalM / gcdf$origM - 1) * 100     # percent growth
gcdf$smallBiz     <- ifelse(gcdf$setAside == "NONE", 0, 1)    # 1 = small business set-aside
gcdf$singleBid    <- ifelse(gcdf$offers == 1, 1, 0)
gcdf$lengthMonths <- as.numeric(as.Date(gcdf$endDate) - as.Date(gcdf$startDate)) / 30.44

# drop phased contracts: a few big projects award the design phase first and
# add the construction phase later. that is a second award, not a cost overrun.
# cut anything over 200% growth. this drops 9 contracts, from 3.3x to 185x the
# original award. three of them are near 3.3x and could be real overruns, so
# section 4 checks other cutoffs.
gcdf[gcdf$costGrowth > 200, c("recipient", "origM", "finalM", "costGrowth")]
gcdf <- gcdf[gcdf$costGrowth <= 200, ]
dim(gcdf)

gcdf$myVar <- gcdf$costGrowth
varName <- "Cost Growth (%)"

########################################################################
# 3. Graphical Analysis
# histograms of all of the variables
par(mfrow = c(2, 3))
hist(gcdf$myVar,        main = paste("Fig. 1", varName),  xlab = "% growth")
hist(gcdf$offers,       main = "Fig. 2 Number of Offers", xlab = "offers")
hist(gcdf$lengthMonths, main = "Fig. 3 Contract Length",  xlab = "months")
hist(gcdf$origM,        main = "Fig. 4 Original Award",   xlab = "$ millions")
barplot(table(gcdf$smallBiz),  main = "Fig. 5 Small Business Set-Aside (1 = yes)")
barplot(table(gcdf$singleBid), main = "Fig. 6 Single Bid (1 = yes)")

# scatterplots of the DV against each IV, r in the subtitle
par(mfrow = c(2, 2))
plot(gcdf$offers, gcdf$myVar, main = "Fig. 7 Cost Growth v Offers",
     xlab = "Number of offers", ylab = varName,
     sub = paste("r =", round(cor(gcdf$offers, gcdf$myVar), 3)))
abline(lm(myVar ~ offers, data = gcdf), col = "red")   # straight line, most contracts have 1 offer so a smoother breaks
scatter.smooth(gcdf$lengthMonths, gcdf$myVar, main = "Fig. 8 Cost Growth v Length",
               xlab = "Contract length (months)", ylab = varName,
               sub = paste("r =", round(cor(gcdf$lengthMonths, gcdf$myVar), 3)))
scatter.smooth(gcdf$origM, gcdf$myVar, main = "Fig. 9 Cost Growth v Original Award",
               xlab = "Original award ($M)", ylab = varName,
               sub = paste("r =", round(cor(gcdf$origM, gcdf$myVar), 3)))
boxplot(myVar ~ smallBiz, data = gcdf, main = "Fig. 10 Cost Growth by Set-Aside",
        names = c("Open", "Set-aside"), ylab = varName,
        sub = paste("r =", round(cor(gcdf$smallBiz, gcdf$myVar), 3)))

########################################################################
# Analytical Methods
# 1. Descriptive Statistics
mean(gcdf$myVar); median(gcdf$myVar)
summary(gcdf[, c("myVar", "offers", "lengthMonths", "origM", "smallBiz")])
# extra summary table from class, skipped if the YRmisc package is not installed
if (requireNamespace("YRmisc", quietly = TRUE)) print(YRmisc::ds.summ(gcdf[, c("myVar", "offers", "lengthMonths", "origM", "smallBiz")], 2))

# single bid v competed
tapply(gcdf$myVar, gcdf$singleBid, mean)
tapply(gcdf$myVar, gcdf$singleBid, median)
table(gcdf$setAside, gcdf$singleBid)   # most single bids are 8(a) sole source awards

# 2. Correlation
round(cor(gcdf[, c("myVar", "offers", "lengthMonths", "origM", "smallBiz")]), 3)

# 3. Regression
# OLS
fit <- lm(myVar ~ offers + lengthMonths + origM + smallBiz,
          data = gcdf, na.action = na.omit)
summary(fit)

library(lmtest)
dwtest(fit)    # Durbin-Watson

pv <- predict(fit)
rv <- resid(fit)
par(mfcol = c(2, 2))
hist(rv, main = "Fig. 11 Residuals")
plot(pv, gcdf$myVar, main = "Fig. 12 Act v Pred")
scatter.smooth(pv, gcdf$myVar, main = "Fig. 13 Act v Pred")
qqnorm(rv); qqline(rv)

# Regression - Advanced - GAM
library(gam)
fitG <- gam(myVar ~ s(offers) + s(lengthMonths) + s(origM) + smallBiz,
            data = gcdf, na.action = na.omit)
summary(fitG)
pvG <- predict(fitG)
cor(gcdf$myVar, pvG)^2     # GAM R2, compare to OLS
par(mfrow = c(2, 2))
plot(fitG)

########################################################################
# 4. Checks: how much should I trust the regression?

# A. take contract length out. endDate is the final end date, so a contract
#    that grows also gets longer. length is partly a result of cost growth.
fitNoLen <- lm(myVar ~ offers + origM + smallBiz, data = gcdf)
summary(fitNoLen)

# B. does the answer depend on the 200% cutoff?
gAll <- as.data.frame(gsaK)
gAll$myVar        <- (gAll$finalM / gAll$origM - 1) * 100
gAll$smallBiz     <- ifelse(gAll$setAside == "NONE", 0, 1)
gAll$lengthMonths <- as.numeric(as.Date(gAll$endDate) - as.Date(gAll$startDate)) / 30.44
cutTable <- data.frame(cutoff = c(50, 100, 200, 300), n = NA, offersSlope = NA, pValue = NA)
for (i in 1:nrow(cutTable)) {
  d <- gAll[gAll$myVar <= cutTable$cutoff[i], ]
  s <- summary(lm(myVar ~ offers + lengthMonths + origM + smallBiz, data = d))
  cutTable$n[i]           <- nrow(d)
  cutTable$offersSlope[i] <- round(s$coefficients["offers", 1], 2)
  cutTable$pValue[i]      <- round(s$coefficients["offers", 4], 3)
}
cutTable

########################################################################
# Appendix I - the dataset
print(gcdf[, c("piid", "recipient", "startDate", "origM", "finalM", "costGrowth",
               "offers", "lengthMonths", "smallBiz")], row.names = FALSE)
