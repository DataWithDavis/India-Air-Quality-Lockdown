# Did the 2020 lockdown clean India's air?

I compared PM2.5 (very small dust and smoke particles) in 18 Indian cities during the 2020 lockdown with the same dates in 2019, using Python, MySQL and Power BI.

PM2.5 fell about 36%. But it was already about 16% lower before the lockdown started, so the lockdown can't explain the whole drop. My estimate for the extra drop is about 20 points, or about 16 if I only compare dry days with similar wind.

Days with PM2.5 above 60 (India's daily limit) went from 30% to 9%.

## Dashboard

![Dashboard page 1: Lockdown effect](images/dashboard_lockdown.png)

On the second page you can pick a city and see its daily PM2.5.

![Dashboard page 2: City explorer](images/dashboard_cities.png)

## The data

I used the [Air Quality Data in India (2015 - 2020)](https://www.kaggle.com/datasets/rohanrao/air-quality-data-in-india) dataset from Kaggle (CC0 license). The readings come from the Central Pollution Control Board (CPCB). It has several files, and I only needed `city_day.csv`: 29,531 rows, 26 cities, from 1 January 2015 to 1 July 2020.

The lockdown period I use is 25 March to 31 May 2020. I compare it with the same dates in 2019 because winter air is much worse than summer air, so comparing with the months just before would be unfair.

I kept a city only if it had at least 50 days of PM2.5 readings in both years. That left 18 of the 26. I also tried 30, 60 and 65 days, and the average drop stayed between 36% and 39%. Bhopal didn't make it because its readings only start in September 2019.

The daily rain and wind come from [Open-Meteo](https://open-meteo.com/) (CC BY 4.0 license).

PM2.5 is missing in about 16% of the rows. I left those days out. Filling them with an average would mean making up air readings.

## What I found

### PM2.5 fell in all 18 cities

The average drop was 36%. Ahmedabad fell the most (62%) and Mumbai the least (under 1%). I used a paired t-test, because every city is measured twice, and the p-value is below 0.001. A drop this big is very unlikely to be just chance.

![Change per city](images/change_by_city.png)

### Part of the drop came before the lockdown

From 1 January to 24 March 2020, PM2.5 was already about 16% lower than in 2019. Taking that away from 36% leaves an extra drop of about 20 points. The 95% range is 10 to 31 points.

![Before vs during the lockdown](images/before_vs_during.png)

I also did the same steps for years without a lockdown:

| Years compared | Extra change after 25 March | Cities |
|---|---|---|
| 2017 to 2018 | -22 points | 5 |
| 2018 to 2019 | +14 points | 13 |
| 2019 to 2020 (lockdown) | -18 points | 17 |

The lockdown year has 17 cities here because Guwahati has too few days in early 2019. A gap this big also appeared in 2018, so I can't say that all of the extra drop comes from the lockdown. The 2018 number uses only 5 cities, so it is weak.

### Rain and wind explain only a small part

Rain washes dust out of the air and wind blows it away, so I added daily rain and wind for the 18 cities. During the lockdown, 19% of days were rainy, compared with 13% in 2019. The wind was almost the same.

Then I kept only dry days, and compared calm days with calm days and windy days with windy days. The extra drop became about 16 points instead of 20, with a 95% range of 5 to 27.

### The drop got smaller when the rules were relaxed

| Lockdown phase | Change in PM2.5 |
|---|---|
| Phase 1 (25 Mar - 14 Apr) | -29% |
| Phase 2 (15 Apr - 3 May) | -43% |
| Phase 3 (4 - 17 May) | -44% |
| Phase 4 (18 - 31 May) | -24% |

This fits the idea that the lockdown helped, but it doesn't prove it (SQL Q8).

### Mumbai hardly changed

Mumbai's PM2.5 was 19.6 in 2019 and 19.5 in 2020. That looks like the lockdown did nothing there, but NO2, a gas that comes mostly from vehicles, fell 54%. That suggests there was much less traffic.

PM2.5 was already very low in Mumbai at that time of year, so it had little room to fall. Mumbai was also 16% worse than 2019 just before the lockdown, and then came back level with 2019.

![Mumbai daily PM2.5](images/mumbai_daily.png)

### June was still cleaner

In June 2020, the first month after unlock, 15 of the 18 cities had cleaner air than in June 2019. The middle city (median) was 29% lower. The average is only 17% lower because Brajrajnagar went up 147%, with just 19 days of readings.

I can't say what happened later because the data stops on 1 July.

![Monthly PM2.5](images/monthly_2019_vs_2020.png)

## Recommendations

1. Plan for winter first. In 22 of the 26 cities the worst month is November, December or January (SQL Q5), so that is when action against pollution is needed most.
2. Don't judge a pollution rule with a simple before and after. Compare the same dates in earlier years, and check if the air was already changing before the rule started.

## Things I learned

- Compare the same season. Pollution falls from winter to summer anyway, so comparing March with February would show a fake drop.
- Check the period before too. If I had stopped at 36%, I would have given the lockdown too much credit.
- Look for strange values. Guwahati shows a PM2.5 of 917 on 4 May 2019, when the days around it are between about 20 and 60. Without that one day, Guwahati's drop is 5% instead of 26%. The average of all 18 cities only moves from 36% to 35%.

## Limitations

- The data ends on 1 July 2020, so I can't show if the pollution came back later in the year.
- The weather data comes from a model, not from the measuring stations. I only checked rain and wind, not temperature or wind direction.
- The main numbers compare 2020 only with 2019. If 2019 was an unusual year, they would change.
- Guwahati has only 37 days of readings in January to March 2019. Without Guwahati, the extra drop is about 18 points instead of 20.
- The number of measuring stations in a city can change over time.

## Files

| File | What it does |
|---|---|
| `notebooks/analysis.ipynb` | The full analysis and the charts. It also saves the two small files Power BI uses |
| `sql/01_setup_and_load.sql` | Creates the MySQL database and loads the CSV file |
| `sql/lockdown_questions.sql` | Answers 8 questions with SQL, with the finding above each query (Q6 and Q7 give the same numbers as Python) |
| `powerbi/AirQuality.pbip` | The Power BI dashboard |
| `images/` | Charts and dashboard screenshots |
| `requirements.txt` | The Python libraries the notebook needs |

## How to run it

1. Download `city_day.csv` from Kaggle and put it in `data/raw/`.
2. Install the libraries with `pip install -r requirements.txt`. I used Python 3.14.
3. Open `notebooks/analysis.ipynb` and run all cells. The first run needs internet to download the weather, which takes about a minute and a half. This also creates the files in `data/processed/`.
4. For the SQL part, change the folder path in `sql/01_setup_and_load.sql`, run it, and then run `sql/lockdown_questions.sql`.
5. For the dashboard, open `powerbi/AirQuality.pbip` in Power BI Desktop. Go to Transform data > Edit parameters, change `DataFolder` to your own `data\processed\` folder (keep the `\` at the end), and click Refresh.
