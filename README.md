# RailMonitor: Microservice Failure Detection and Human-Supervised Recovery Using MATLAB

[Final Project Report (PDF)](202651200011-Kobra%20Mst%20Jannatul-Final%20Report.pdf) | [Experimental Coverage](coverage.csv) | [Additional Trials](additional_trials.csv)

## 1. Project Overview

RailMonitor is a MATLAB-based simulation system developed to detect microservice failures and support operator-controlled recovery in online train ticket booking systems.

The system uses a decision tree algorithm to identify service failures and recommend appropriate recovery actions. The operator reviews the detected problem before approving recovery.

## 2. System Dashboard

![RailMonitor Dashboard](data/dashboard.webp)

## 3. Main Features

- Real-time simulation and service monitoring
- Decision tree-based failure detection
- Automatic and manual fault injection
- Human-supervised recovery
- Performance monitoring and visualisation
- Experimental data collection
- CSV and graphical report generation
- Comparison between machine learning and rule-based methods

## 4. Monitored Microservices

| Service ID | Microservice | Function |
|---|---|---|
| 1 | Login | User authentication |
| 2 | Train Search | Train availability search |
| 3 | Reservation | Seat reservation |
| 4 | Payment | Payment processing |
| 5 | Confirmation | Ticket confirmation |

## 5. Simulated Failure Types

- CPU Overload
- Memory Pressure
- Network Timeout
- Service Errors

The combination of five microservices and four failure types produces 20 experimental scenarios.

## 6. Software Requirements

- MATLAB Desktop R2021a or later (target version)
- Python 3 for experimental data verification
- NumPy
- Pandas

The MATLAB simulation does not require an external machine learning toolbox or an internet connection.

## 7. Installation and Execution

Download or clone the repository.

```bash
git clone https://github.com/mstjannatulkobra-dot/RailMonitor-MATLAB.git
```

Open the project directory in MATLAB and run the following commands separately.

### Model Testing

```matlab
RailMonitor('test')
```

### Launch Application

```matlab
RailMonitor
```

## 8. Simulation Procedure

1. Click Start to begin monitoring.
2. Select a microservice.
3. Select a failure type.
4. Click Generate Failure.
5. Review the detected failure and recovery recommendation.
6. Select Approve Recovery or Decline.
7. Repeat the experiment for different failure scenarios.
8. Pause the simulation and export the experimental results.

Automatic fault generation can also be enabled at 20-tick intervals.

## 9. Experimental Results

| Performance Metric | Result |
|---|---:|
| Training Samples | 1,500 |
| Testing Samples | 500 |
| Simulation Ticks | 3,690 |
| Service Observations | 18,450 |
| Monitored Microservices | 5 |
| Failure Types | 4 |
| Experimental Scenarios | 20 |
| Completed Recoveries | 129 |
| Average Service Availability | 96.22% |
| Workflow Availability | 81.08% |
| Mean Recovery Duration | 5.41 ticks |
| Median Recovery Duration | 2 ticks |
| Maximum Recovery Duration | 87 ticks |

## 10. Performance Comparison

![Performance Comparison](comparison.png)

| Performance Metric | Decision Tree | Rule-Based Method |
|---|---:|---:|
| Classification Accuracy | 97.40% | 88.00% |
| Detection Recall | 99.25% | 87.00% |
| False Alarm Rate | 4.00% | 1.00% |
| Correct Classifications | 487 | 440 |
| Detected Faults | 397 | 348 |

The decision tree achieved a classification accuracy improvement of 9.4 percentage points on the held-out synthetic test dataset. However, it produced more false alarms than the rule-based method.

Both methods correctly classified all 18,450 observations in the interactive simulation, where the simulated failure symptoms were more distinct.

## 11. Failure Scenario Coverage

| Microservice | CPU Overload | Memory Pressure | Network Timeout | Service Errors | Total |
|---|---:|---:|---:|---:|---:|
| Login | 2 | 8 | 12 | 5 | 27 |
| Train Search | 11 | 6 | 3 | 4 | 24 |
| Reservation | 4 | 5 | 3 | 9 | 21 |
| Payment | 7 | 3 | 13 | 8 | 31 |
| Confirmation | 10 | 3 | 7 | 6 | 26 |
| **Total** | **34** | **25** | **38** | **32** | **129** |

All 20 failure scenarios were covered during the simulation.

## 12. Recovery Duration Analysis

![Recovery Duration](duration.png)

The average recovery duration was 5.41 simulation ticks. The median recovery duration was two ticks, while the 95th percentile was 13 ticks.

Recovery duration includes the time taken by the operator to approve recovery. Simulation ticks cannot be directly converted into elapsed seconds.

## 13. Experimental Data Verification

Run the following command from the repository directory.

```bash
python verify.py
```

The verification script performs the following operations:

- Validates the experimental datasets.
- Reconstructs recorded failure intervals.
- Checks service availability calculations.
- Verifies the decision tree confusion matrix.
- Generates experimental coverage tables.
- Identifies additional testing requirements.

## 14. Repository Contents

| File or Directory | Description |
|---|---|
| RailMonitor.m | Main MATLAB application |
| README.md | Project documentation |
| data/ | Experimental datasets and screenshots |
| verify.py | Experimental data verification script |
| comparison.png | Classification performance comparison |
| duration.png | Recovery duration visualisation |
| coverage.csv | Failure scenario coverage |
| additional_trials.csv | Additional experimental requirements |

## 15. Limitations and Future Work

The experimental results were obtained using synthetic data. The current implementation supports one active fault at a time.

Future work may include:

- Integration with real-world microservice environments
- Simultaneous failure detection
- Evaluation using multiple random seeds
- Wall-clock recovery time measurement
- Integration with cloud monitoring platforms
- Evaluation using real operational datasets

## 16. Project Report

[View Final Project Report (PDF)](202651200011-Kobra%20Mst%20Jannatul-Final%20Report.pdf)

## 17. Author

Mst Jannatul Kobra

Academic Software Development Project

## Disclaimer

This project was developed for academic and experimental purposes. All service measurements and failures are simulated. No real financial transactions or railway infrastructure are involved.
