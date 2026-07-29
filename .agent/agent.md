# 🚀 Full Development Specification & Prompt Guide - Tanseeq App

> **Target Audience:** AI Developer / Coding Assistant / Full-Stack Agent  
> **Project Name:** تنسيقي (Tanseeqi) - High School College Predictor & Advisory Platform  
> **Primary Tech Stack:** Flutter (Frontend), Node.js / Python / Firebase (Backend), Clean Architecture + BLoC  

---

## 📌 1. Executive Overview
This document specifies the minimal, high-impact core features required to build a functional, smart College Predictor & Advisory Mobile Application for Egyptian High School Students (Thanaweya Amma). 

The system relies on historic coordinate data (2024 & 2025) calculated on a **Percentage Basis (%)** to account for differing yearly maximum totals (410 total in 2024 vs 320 total in 2025).

---

## 👤 2. Key User Stories (Core Scope Only)

### 🟢 US-01: Score & Stream Input (مدخلات الطالب)
* **As a** high school student,
* **I want to** select my target year, academic branch (علمي علوم / علمي رياضة / أدبي), and enter my total score,
* **So that** the app immediately calculates my percentage (%) and presents relevant colleges.

### 🔵 US-02: College Discovery & Smart Search (استكشاف الكليات والبحث)
* **As a** student,
* **I want to** search and filter colleges by city (المحافظة) and type (حكومي / أهلية / خاص),
* **So that** I can easily find colleges matching my geographic and financial preferences.

### 🟡 US-03: College Acceptance Prediction Engine (توقع القبول الذكي)
* **As a** student preparing my preference list (الرغبات),
* **I want to** see which colleges fall into **Safe (🟢)**, **Target (🟡)**, or **Risk (🔴)** zones based on weighted 2-year trends,
* **So that** I can make safe, educated decisions when submitting official college choices.

### 🟣 US-04: Side-by-Side Comparison (مقارنة كليتين)
* **As a** undecided student,
* **I want to** compare two colleges side-by-side (study duration, historical score trends, career paths),
* **So that** I can decide between two competing choices.

---

## 🎨 3. UI/UX Design & Screen Architecture

### 📱 Screen 1: Home & Input Screen (`/home`)
* **Header:** Clean branding title "تنسيقي" + subtitled description.
* **Academic Branch Picker:** 3 Card Selectors with icons:
  * 🧬 علمي علوم (`science_nature`)
  * 📐 علمي رياضة (`science_math`)
  * 📚 أدبي (`literary`)
* **Score Input Field:**
  * Numeric input with live percent calculation: $\text{Percent} = (\text{Score} / \text{MaxScore}) \times 100$.
  * Visual indicator bar showing the percentage live as the user types.
* **Primary CTA:** Prominent button `"احسب توضي وتنسيقي 🚀"`.

### 📱 Screen 2: Prediction & Discovery Screen (`/predictions`)
* **3 Tab Views / Categorized Lists:**
  * **🟢 المنطقة الآمنة (Safe Zone):** Student percentage $\ge$ Predicted $+ 1.0\%$.
  * **🟡 المستهدفة (Target Zone):** Difference between $-0.5\%$ and $+0.9\%$.
  * **🔴 منطقة المخاطرة (Risk Zone):** Student percentage $<$ Predicted $-0.5\%$.
* **Faculty Card Component:**
  * College Name & University (e.g., كلية الطب البشري - جامعة القاهرة).
  * Tag badges for City (القاهرة) and Education Type (حكومي).
  * Historical minimum percent badges ($2024$ vs $2025$).
  * Delta Badge: `+1.8% أعلى من الحد الأدنى` (Green) or `-0.8% أقل من الحد الأدنى` (Red).

### 📱 Screen 3: College Details Screen (`/faculty/:id`)
* **Overview Section:** Brief introduction, study duration (e.g., 5 years), official website button.
* **Historical Trend Chart:** Simple Line Chart plotting minimum percentages over available years.
* **Career Opportunities List:** Bulleted tags for post-graduation career paths.
* **Compare Button:** Floating CTA to select another college for comparison.

### 📱 Screen 4: Comparison Screen (`/compare`)
* **Side-by-Side Dual Column Layout:**
  * Header showing College A vs College B.
  * Comparison rows: 2025 Minimum %, 2024 Minimum %, Duration, Type, Location, Top Careers.

---

## 📐 4. Core Mathematical Logic & Business Rules

### 1. Score-to-Percentage Normalization
$$\text{Student \%} = \left( \frac{\text{studentDegree}}{\text{maxScoreOfSelectedYear}} \right) \times 100$$
* *2024 Max Score:* 410
* *2025 Max Score:* 320

### 2. Weighted Historical Prediction Formula
$$P_{\text{predicted}} = (P_{2025} \times 0.6) + (P_{2024} \times 0.4)$$

### 3. Classification Categorization
* `SAFE` if $\text{Student \%} - P_{\text{predicted}} \ge 1.0\%$
* `TARGET` if $-0.5\% \le (\text{Student \%} - P_{\text{predicted}}) < 1.0\%$
* `RISK` if $\text{Student \%} - P_{\text{predicted}} < -0.5\%$

---

## 🔌 5. Minimal Backend API Endpoints

### 1. `GET /api/v1/config`
* **Purpose:** Fetch system constants (supported years, branch max scores).

### 2. `POST /api/v1/predict`
* **Request:**
```json
{
  "studentDegree": 300,
  "maxScore": 320,
  "section": "science_nature",
  "city": "القاهرة" // Optional filter
}