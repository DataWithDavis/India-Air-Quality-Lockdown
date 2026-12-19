# Did the 2020 lockdown clean India's air?

I compared the air in 18 Indian cities during the 2020 lockdown with the same dates in 2019, using Python, MySQL and Power BI. I looked at PM2.5, the very small dust and smoke particles in the air.

The short answer: PM2.5 fell 36%, but it was already 16% lower before the lockdown started. So the lockdown can't explain the whole drop. The extra drop is about 20 points, or 16 if I only compare days with similar weather. Normal years can move this much too, so I can't prove that the lockdown caused it.

## Dashboard

![Dashboard page 1: Lockdown effect](images/dashboard_lockdown.png)

![Dashboard page 2: City explorer](images/dashboard_cities.png)

## The data

The [Air Quality Data in India](https://www.kaggle.com/datasets/rohanrao/air-quality-data-in-india) dataset on Kaggle (CC0) has daily readings from the Central Pollution Control Board. I used `city_day.csv`: 26 cities, from January 2015 to 1 July 2020. The daily rain and wind come from [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).

I only kept cities with at least 50 days of PM2.5 readings in both years, which left 18. Bhopal isn't one of them because its readings start in September 2019. About 16% of the PM2.5 values are missing, and I left those days out instead of filling them with an average.

When I say "lockdown" I mean 25 March to 31 May 2020.

## What I found

### PM2.5 fell in all 18 cities

Ahmedabad fell the most (62%) and Mumbai the least (under 1%). Days above India's daily limit of 60 went from 30% to 9%. A paired t-test gives p below 0.001, so a drop this big is very unlikely to be chance.

![Change per city](images/change_by_city.png)

### But the air was already cleaner before

From 1 January to 24 March 2020, PM2.5 was already 16% lower than in 2019. Taking that away from 36% leaves about 20 points (95% range: 10 to 31). This range only shows how much the cities differ from each other. It doesn't show how much the air changes from year to year.

![Before vs during the lockdown](images/before_vs_during.png)

Does a gap like this also show up in normal years? I did the same steps for 2018 and 2019, when there was no lockdown:

| Year | Extra change | Cities |
|---|---|---|
| 2018 | 22 points lower | 5 |
| 2019 | 14 points higher | 13 |
| 2020 (lockdown) | 18 points lower | 17 |

2020 shows 18 here and not 20, because Guwahati doesn't have enough days in early 2019 for this check.

So the gap can be big in a normal year, and it can go either way. The 2018 number uses only 5 cities, so it's weak. Still, the lockdown probably helped, but I can't say how many of the 20 points came from it.

### Rain and wind explain only a small part

Could it be the weather instead? There were more rainy days in 2020 (19%, against 13% in 2019), and rain washes dust out of the air. So I kept only dry days, and compared calm days with calm days and windy days with windy days. The extra drop went from 20 points to 16 (95% range: 5 to 27).

### Mumbai hardly changed

Mumbai's PM2.5 was 19.6 in 2019 and 19.5 in 2020. But NO2, a gas that comes mostly from vehicles, fell 54%, so there was probably much less traffic. PM2.5 was already very low there at that time of year, so it had little room to fall.

![Mumbai daily PM2.5](images/mumbai_daily.png)

### June was still cleaner

In June 2020, after the lockdown ended, 15 of the 18 cities still had cleaner air than in June 2019. The data stops on 1 July, so I can't say what happened later.

![Monthly PM2.5](images/monthly_2019_vs_2020.png)

## Recommendations

1. Plan for winter first. In 22 of the 26 cities, the worst month is November, December or January.
2. Don't judge a pollution rule by a simple before and after. Compare the same dates in earlier years, and check if the air was already changing.

## Limitations

- The weather comes from a model, not from the measuring stations. I didn't check temperature or wind direction.
- The main numbers compare 2020 only with 2019.
- Guwahati has one strange reading, 917 on 4 May 2019. Without it, Guwahati's drop is 5% instead of 26%, and the average of all 18 cities is 35% instead of 36%.
- The number of measuring stations in a city can change over time.

## Files

| File | What it does |
|---|---|
| `notebooks/analysis.ipynb` | The full analysis and the charts |
| `sql/01_setup_and_load.sql` | Creates the database and loads the CSV file |
| `sql/lockdown_questions.sql` | Answers 8 questions, with the finding above each query |
| `powerbi/AirQuality.pbip` | The Power BI dashboard |

## How to run it

1. Download `city_day.csv` from Kaggle and put it in `data/raw/`.
2. Run `pip install -r requirements.txt`. I used Python 3.14.
3. Open `notebooks/analysis.ipynb` and run all cells. The first run downloads the weather, so it needs internet and takes about a minute and a half.
4. For the SQL part, change the folder path in `sql/01_setup_and_load.sql` and run it. Then run `sql/lockdown_questions.sql`.
5. For the dashboard, open `powerbi/AirQuality.pbip`. Go to Transform data > Edit parameters, change `DataFolder` to your own `data\processed\` folder (keep the `\` at the end), and click Refresh.
