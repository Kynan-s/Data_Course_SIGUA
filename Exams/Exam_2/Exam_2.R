library(tidyverse)
library(modelr)
library(easystats)

df = read_csv("unicef-u5mr.csv")
View(df)



# Turn the 66 year columns into two columns: Year and U5MR
long = df %>%
  pivot_longer(cols = starts_with("U5MR"),
               names_to = "Year",
               values_to = "U5MR",
               names_prefix = "U5MR.") %>%       
  mutate(Year = as.numeric(Year)) %>%           
  filter(!is.na(U5MR))                          



# each country over time
p1 = ggplot(long, aes(x = Year, y = U5MR, group = CountryName)) +
  geom_line() +
  facet_wrap(~Continent)
p1
ggsave("SIGUA_Plot_1.png", p1, width = 10, height = 6)


# Average for each continent every year
means = long %>%
  group_by(Continent, Year) %>%
  summarize(Mean_U5MR = mean(U5MR))

p2 = ggplot(means, aes(x = Year, y = Mean_U5MR, color = Continent)) +
  geom_line(linewidth = 2)
p2
ggsave("SIGUA_Plot_2.png", p2, width = 8, height = 5)



# comparing each model
mod1 = lm(U5MR ~ Year, data = long)                
mod2 = lm(U5MR ~ Year + Continent, data = long)   
mod3 = lm(U5MR ~ Year * Continent, data = long)   

compare_performance(mod1, mod2, mod3)
# The best model is mod3 because it has the highest R2


#Plotting the predictions
preds = long %>% gather_predictions(mod1, mod2, mod3)

p3 = ggplot(preds, aes(x = Year, y = pred, color = Continent)) +
  geom_line(linewidth = 1.5) +
  facet_wrap(~model)
p3