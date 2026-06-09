# AuraExam – Online Examination System

## Overview

AuraExam is a full-stack Online Examination Management System developed using Java, Jakarta EE, JSP, Servlets, MySQL, Maven, and Apache Tomcat.

The platform enables secure online examinations with role-based authentication, automated evaluation, real-time answer saving, performance analytics, and comprehensive administrative controls.

This project was developed as part of practical learning and internship preparation to demonstrate enterprise Java development concepts and database-driven web application architecture.

---

## Key Features

### Candidate Module

* User Registration & Login
* Secure Authentication
* Available Exams Dashboard
* Timed Online MCQ Examinations
* Auto-Save Answer Functionality
* Exam Navigation Panel
* Attempt History
* Instant Result Generation
* Detailed Performance Analysis

### Admin Module

* Admin Authentication
* Create New Exams
* Edit Existing Exams
* Delete Exams
* Question Bank Management
* Student Monitoring
* Result Management
* Platform Analytics Dashboard
* Examination Performance Tracking

---

## Technology Stack

### Backend

* Java 17
* Jakarta EE (Servlets & JSP)
* Maven

### Database

* MySQL 8

### Server

* Apache Tomcat 10+

### Security

* BCrypt Password Hashing
* Session Management
* Role-Based Authorization

### Frontend

* HTML
* CSS
* JavaScript
* JSP

---

## System Architecture

```text
Client Browser
      │
      ▼
 JSP / HTML / CSS / JS
      │
      ▼
 Jakarta Servlets
      │
      ▼
 Service Layer
      │
      ▼
 MySQL Database
```

---

## Major Functionalities

### Authentication System

* Candidate Registration
* Candidate Login
* Admin Login
* Session Protection
* Password Encryption

### Examination Engine

* Timed Assessments
* Auto Submission
* Auto Save
* Multiple Choice Questions
* Instant Evaluation

### Result Processing

* Score Calculation
* Pass/Fail Determination
* Performance Metrics
* Historical Records

### Administration

* Exam Management
* Question Management
* Candidate Monitoring
* Result Analytics

---

## Database Design

The application uses relational database architecture with entities such as:

* Users
* Exams
* Questions
* Options
* Attempts
* Answers
* Results

Relationships are maintained using primary and foreign key constraints.

---

## Installation

### Clone Repository

```bash
git clone https://github.com/AditiPatel18/AuraExam.git
cd AuraExam
```

### Configure Database

Update database credentials inside:

```properties
src/main/resources/db.properties
```

### Build Project

```bash
mvn clean package
```

### Deploy WAR

Copy generated WAR file from:

```text
target/exam-system.war
```

to:

```text
apache-tomcat/webapps/
```

### Start Tomcat

```bash
startup.bat
```

Access:

```text
http://localhost:8080/exam-system
```

---

## Screenshots

### Login Page

login.png

### Student Dashboard

student-dashboard.png

### Exam Interface

exam-console.png

### Results Page

result-page.png

### Admin Dashboard

admin-dashboard.png

---

## Learning Outcomes

Through this project I gained hands-on experience with:

* Enterprise Java Development
* MVC Architecture
* Session Management
* Authentication & Authorization
* Database Design
* JDBC Integration
* Maven Build Lifecycle
* Apache Tomcat Deployment
* Real-Time Exam Systems

---

## Future Enhancements

* Email Notifications
* Advanced Reporting
* AI-Based Proctoring
* Adaptive Assessments
* Question Import/Export

---

## Author

Aditi Patel

Java Full Stack Developer | Internship Project
