# E-Commerce A/B Testing: Experiment Analysis & Machine Learning

**Author:** Saurav Kumar Prasad

**Tech Stack:** Python | PostgreSQL | Power BI | Machine Learning

## 1. Project Overview

This project evaluates an e-commerce A/B testing experiment to determine whether a newly designed landing page improves user conversion rates compared to the existing landing page.

The project combines statistical hypothesis testing, SQL analytics, interactive Power BI dashboards, and machine learning to generate actionable business insights.

## 2. Business Problem

The business wants to understand whether introducing a new landing page leads to higher customer conversion rates.

The objective is to use experimental data and statistical evidence to determine whether the new landing page should replace the existing version.

## 3. Project Objectives

- Clean and preprocess experimental data.
- Perform Exploratory Data Analysis (EDA).
- Analyze user behavior using PostgreSQL.
- Compare control and treatment conversion rates.
- Perform statistical hypothesis testing.
- Build an interactive Power BI dashboard.
- Explore conversion prediction using Machine Learning.

## 4. Tools & Technologies

| Category | Tools |
|---|---|
| Programming | Python |
| Database | PostgreSQL |
| Data Analysis | Pandas, NumPy |
| Visualization | Matplotlib, Seaborn |
| Business Intelligence | Power BI |
| Machine Learning | Scikit-learn |
| Development | Jupyter Notebook, VS Code |
| Version Control | Git, GitHub |

## 5. Dataset Description

- Total records after cleaning: 290,584
- Unique users: 290,584
- Missing values: 0
- Duplicate records: 0

Important features:
- user_id
- timestamp
- group
- landing_page
- converted

## 6. Project Workflow

1. Data Collection and Understanding
2. Data Cleaning and Preprocessing
3. Exploratory Data Analysis
4. PostgreSQL Business Analysis
5. Statistical A/B Testing
6. Confidence Interval and Effect Size Analysis
7. Power BI Dashboard Development
8. Machine Learning Model Development
9. Model Evaluation and Business Recommendations

## 7. Key Statistical Findings

| Metric | Control | Treatment |
|---|---:|---:|
| Users | 145,274 | 145,310 |
| Conversion Rate | 12.04% | 11.88% |

**Additional Findings:**

- Relative conversion change: -1.31%
- Absolute conversion difference: -0.16 percentage points
- P-value: 0.189883
- 95% Confidence Interval: approximately [-0.394, 0.078] percentage points
- Statistical conclusion: No statistically significant improvement.

The experiment does not provide sufficient evidence that the new landing page improves conversions.

## 8. Power BI Dashboard

An interactive dashboard was developed to analyze:

- Total users and conversions
- Control vs Treatment performance
- Conversion rates
- Relative conversion lift
- Experiment performance
- Statistical conclusions


An interactive two-page Power BI dashboard was developed to analyze the A/B testing experiment.

### Dashboard Overview

![Dashboard Overview](powerbi/dashboard_overview.jpg)

### Experiment Analysis

![Experiment Analysis](powerbi/dashboard_experiment_analysis.png)

The dashboard provides insights into:
- Total users and conversions
- Control vs Treatment performance
- Conversion rates
- Relative conversion lift
- Experiment performance and statistical conclusions

## 9. Machine Learning

Two classification algorithms were explored:

- Logistic Regression
- Random Forest Classifier

### Model Evaluation

| Model | Accuracy | Precision | Recall | F1 Score | ROC-AUC |
|---|---:|---:|---:|---:|---:|
| Logistic Regression | 88.04% | 0.00 | 0.00 | 0.00 | 0.505 |
| Random Forest | 88.04% | 0.00 | 0.00 | 0.00 | 0.504 |

**Important Observation:**

Both models showed poor predictive performance. The high accuracy is misleading because the dataset is imbalanced, with approximately 88% non-conversion cases.

The models failed to identify positive conversion cases at the default classification threshold. Their ROC-AUC scores are close to 0.50, indicating almost random discrimination.

Further feature engineering, threshold optimization, and model experimentation would be required.

## 10. Business Recommendations

1. Do not replace the existing landing page based on the current experiment.
2. Investigate user experience and landing page engagement.
3. Conduct further experiments with improved design variations.
4. Collect additional behavioral features for predictive modeling.
5. Monitor conversion performance continuously.

## 11. Project Structure

```text
E-Commerce-AB-Testing/
│
├── data/
├── notebooks/
├── powerbi/
├── reports/
│   └── E-Commerce_AB_Testing_Project_Report.pdf
│
├── ab_testing.sql
├── requirements.txt
├── .gitignore
└── README.md
```

## 12. Project Report

Read the complete professional project report:

[Download Project Report](reports/E-Commerce_AB_Testing_Project_Report.pdf)

## 13. Conclusion

This project demonstrates an end-to-end data analytics workflow, combining Python, PostgreSQL, statistical analysis, Power BI, and Machine Learning.

The statistical analysis found no significant improvement in conversion rates from the new landing page. The machine learning experiments also highlighted the challenges of predicting minority-class conversion events in an imbalanced dataset.

The project emphasizes evidence-based business decisions rather than relying solely on model accuracy.

---

**Developed by Saurav Kumar Prasad**

*Aspiring Data Analyst | Python | SQL | Power BI | Machine Learning*