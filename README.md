# RailMonitor | MATLAB service reliability lab

[Read the five-page report](RailMonitor_Final.pdf) · [Coverage](coverage.csv) · [Optional additional trials](additional_trials.csv)

![Paused session](data/dashboard.webp)

This offline simulator models login, train search, reservation, payment and confirmation. A custom decision tree flags faults. A human authorizes clearing the simulated incident. No real payments, cloud services or LLM calls occur.

## Run in MATLAB Desktop
Open this directory as the current folder. Target R2021a or newer. Run separately:

```matlab
RailMonitor('test')
RailMonitor
```

Start monitoring. Select Payment and Network timeout, generate a fault and inspect the warning. Decline once to keep the incident open. Approve Recovery after a matching alert. Export before resetting. Automatic mode randomly selects faults at eligible 20-tick boundaries. Manual actions advance ticks. Operator timing changes the results.

## Audit the submitted run
With Python 3, pandas and numpy installed, run `python verify.py` from this folder. The script validates the session and regenerates the coverage tables for this specific dataset. Do not use Python's -O flag, which disables assertions.

![Test comparison](comparison.png)

The tree classified 487/500 test rows correctly versus 440/500 for rules, with 4 versus 1 false alarms on 100 normal rows. Both methods matched every label in the simpler interactive run. The 129 completed recoveries span 20 combinations. Additional trials are only needed for a minimum of five per combination.

![Duration](duration.png)

## Export dictionary
The data folder holds training and test rows, a tree confusion matrix (actual rows), service-level monitor rows, tick-level history, recovery intervals [StartTick, RestoredTick), the session log and three screenshots. Two local save-path entries were removed from report.txt for privacy. The class and service ID keys are in that log. History row 1 corresponds to tick 1. Availability counts responsive services including waiting stages. The data are synthetic.
