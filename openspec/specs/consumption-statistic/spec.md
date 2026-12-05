# consumption-statistic Specification

## Purpose

How the LINZ NETZ Energy app builds the hourly consumption statistic when the portal has no quarter hours for a day.

## Requirements

### Requirement: Daily values fill days without quarter hours

The app SHALL fill the hours of a day that no other source covers from the portal's daily value of that day, spread over those hours so that the day adds up to the daily value. It SHALL only use the part of the daily value that the covered hours leave over.

#### Scenario: A day has only a daily value

- **WHEN** the portal has a daily value for a day but none of its quarter hours, and no other source covers the day
- **THEN** every hour of the day gets a share of the daily value, the day adds up to it, and these hours are marked as from daily values

#### Scenario: Some hours are covered

- **WHEN** some hours of the day come from the live meter or the portal's quarter hours
- **THEN** those hours keep their values and only the missing hours get the rest of the daily value

#### Scenario: Nothing is left over

- **WHEN** the covered hours already hold the whole daily value
- **THEN** the missing hours stay a gap

### Requirement: Quarter hours replace daily values

Quarter-hour readings SHALL always take precedence over a daily value. The app SHALL look for missing quarter hours and daily values on every portal fetch.

#### Scenario: Quarter hours arrive later

- **WHEN** a day was filled from its daily value and the portal later delivers its quarter hours
- **THEN** the next run uses the quarter hours and the day is no longer marked

### Requirement: Days from daily values are visible

While any day uses a daily value, the app SHALL warn on its page and with a notification that lists the days. The notification SHALL go away when no day uses a daily value any more.

#### Scenario: Warning shown and dismissed

- **WHEN** a run fills a day from its daily value
- **THEN** the page lists the day under "Needs a look" and in the Statistics card, and a notification names it
- **WHEN** a later run has quarter hours for all such days
- **THEN** the notification is dismissed

### Requirement: Gaps and reconstructed history stay as they are

A day with neither quarter hours nor a daily value SHALL stay a gap. A day with any reconstructed quarter hour SHALL never be filled from a daily value.

#### Scenario: No daily value

- **WHEN** the portal has no daily value for a day without quarter hours
- **THEN** its hours stay a gap and the page lists the gap

#### Scenario: Reconstructed day

- **WHEN** a day has reconstructed quarter hours and a daily value
- **THEN** the reconstructed hours are used and no hour of that day is filled from the daily value
