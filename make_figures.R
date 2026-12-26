# makes the charts in the README. run it from the project folder
library(readxl)
gcdf <- as.data.frame(read_excel("data/gsaConstructionContracts.xlsx", sheet = "contracts"))
gcdf$costGrowth   <- (gcdf$finalM / gcdf$origM - 1) * 100
gcdf$lengthMonths <- as.numeric(as.Date(gcdf$endDate) - as.Date(gcdf$startDate)) / 30.44
gcdf <- gcdf[gcdf$costGrowth <= 200, ]

grp <- cut(gcdf$offers, c(0, 1, 3, Inf), labels = c("1 offer", "2 to 3", "4 or more"))
grp <- factor(paste0(grp, "\n(n = ", table(grp)[grp], ")"),
              levels = paste0(levels(grp), "\n(n = ", table(grp), ")"))
png("figures/cost_growth_by_offers.png", width = 1600, height = 1000, res = 200)
par(mar = c(4.5, 4.5, 3, 1))
boxplot(gcdf$costGrowth ~ grp, col = "lightsteelblue", border = "gray30", outcol = "gray60",
        main = "More bidders did not mean less cost growth",
        xaxt = "n", xlab = "", ylab = "Cost growth over the original award (%)")
axis(1, at = 1:3, labels = levels(grp), padj = 0.6)
dev.off()

png("figures/cost_growth_by_length.png", width = 1600, height = 1000, res = 200)
par(mar = c(4.5, 4.5, 3, 1))
plot(gcdf$lengthMonths, gcdf$costGrowth, pch = 19, col = rgb(0.13, 0.4, 0.67, 0.45),
     main = "Longer contracts grew more, but growth also makes them longer",
     xlab = "Final contract length (months)", ylab = "Cost growth over the original award (%)")
abline(lm(costGrowth ~ lengthMonths, data = gcdf), col = "firebrick", lwd = 2)
dev.off()
