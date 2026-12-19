# Did the 2020 lockdown clean India's air?

PM2.5 fell about 36% during the 2020 lockdown, but the air was already about 16% cleaner before the lockdown started. So the lockdown itself explains roughly 20 points of the drop, not all 36.

PM2.5 means very small dust and smoke particles in the air. I compared 18 Indian cities using Python, MySQL and Power BI.

## Dashboard

![Dashboard page 1: Lockdown effect](images/dashboard_lockdown.png)

![Dashboard page 2: City explorer](images/dashboard_cities.png)

## The data

The [Air Quality Data in India (2015 - 2020)](https://www.kaggle.com/datasets/rohanrao/air-quality-data-in-india) dataset on Kaggle (CC0 license). The readings come from the Central Pollution Control Board (CPCB). I only use `city_day.csv`: 29,531 rows, 26 cities, from 1 January 2015 to 1 July 2020.

- I compare the lockdown (25 March to 31 May 2020) with the **same dates in 2019**, because winter air is always worse than summer air.
- I only kept cities with at least 50 days of PM2.5 readings in both years. That leaves 18 of the 26 cities.
- Bhopal is not one of them. Its readings only start in September 2019, so there is no spring 2019 to compare with.
- PM2.5 is missing in about 16% of the rows. I left those days out and did not fill them with an average, because that would invent air readings.

## What I found

### PM2.5 fell in all 18 cities, but not by the same amount

The average drop was 36%. Ahmedabad fell the most (62%) and Mumbai the least (under 1%). A paired t-test gives a p-value below 0.001, so the drop isn't luck.

![Change per city](images/change_by_city.png)

### Part of the drop was already there

From 1 January to 24 March 2020, before the lockdown, PM2.5 was already about 16% lower than in 2019. If I take that away from the 36%, about 20 points are left for the lockdown. The drop during the lockdown is clearly bigger than the drop before it (p below 0.001).

![Before vs during the lockdown](images/before_vs_during.png)

### Mumbai didn't change, and that's interesting

Mumbai's PM2.5 was 19.6 in 2019 and 19.5 in 2020. But NO2, a gas that comes mostly from vehicles, fell by 54%. So the traffic did stop. Two things explain the flat PM2.5:

- It was already very low at this time of year, so there was little left to fall.
- Before the lockdown, Mumbai was 16% *worse* than in 2019. During the lockdown it came back level with 2019.

![Mumbai daily PM2.5](images/mumbai_daily.png)

### June was still cleaner

In June 2020, the first month after unlock, PM2.5 was 27% lower than in June 2019. The data stops on 1 July 2020, so I can't say what happened after that.

![Monthly PM2.5](images/monthly_2019_vs_2020.png)

## Things I learned

- **Compare the same season.** Pollution always falls from winter to summer, so comparing March with February would show a fake drop.
- **Don't stop at the first number.** "36%" sounds great, but checking the months before the lockdown changed the answer to about 20 points.
- **One bad reading can fool you.** Guwahati shows a PM2.5 of 917 on 4 May 2019, while the days around it are between about 20 and 60. Without that one day, Guwahati's drop is only 5%, not 26%. The average of all 18 cities hardly moves (35% instead of 36%).

## Limitations

- The data ends on 1 July 2020, so I can't show if the pollution came back later in the year.
- Rain and wind also change PM2.5, and this data has no weather. Some of the 20 points could be weather.
- I only compare with one year, 2019. If 2019 was unusual, the numbers would change.
- Guwahati has only 37 days of readings in January to March 2019. Without Guwahati, about 18 points are left for the lockdown instead of 20.
- The number of measuring stations in a city can change over time.

## Files

| File | What it does |
|---|---|
| `notebooks/analysis.ipynb` | The full analysis and the charts. It also saves the two small files Power BI uses |
| `sql/01_setup_and_load.sql` | Creates the MySQL database and loads the CSV file |
| `sql/lockdown_questions.sql` | Answers 6 questions with SQL (Q6 gives the same 16% and 36% as Python) |
| `powerbi/AirQuality.pbip` | The Power BI dashboard |
| `images/` | Charts and dashboard screenshots |
| `requirements.txt` | The Python libraries the notebook needs |

## How to run it

1. Download `city_day.csv` from Kaggle and put it in `data/raw/`.
2. Install the libraries with `pip install -r requirements.txt`. I used Python 3.14.
3. Open `notebooks/analysis.ipynb` and run all cells. This also creates the files in `data/processed/`.
4. For the SQL part, change the folder path in `sql/01_setup_and_load.sql`, run it, and then run `sql/lockdown_questions.sql`.
5. For the dashboard, open `powerbi/AirQuality.pbip` in Power BI Desktop. Go to Transform data > Edit parameters, change `DataFolder` to your own `data\processed\` folder (keep the `\` at the end), and click Refresh.

## Tools

Python (pandas, matplotlib, scipy), MySQL 8, Power BI.
