## ADDED Requirements

### Requirement: Labels fit the tape

Every label SHALL be a 1-bit PNG at 180 dpi, 128 dots high for 24 mm tape or 70 dots high for 12 mm tape, and at most 1000 mm long.

#### Scenario: Wrong height

- **WHEN** a label PNG does not have the height of its tape
- **THEN** building the print job fails and names the expected height

### Requirement: Print by double-click

On a Mac the print tool SHALL list all labels and send the chosen one to the printer over USB or Wi-Fi.

#### Scenario: Printer found

- **WHEN** the user picks a label and the printer is reachable
- **THEN** the label prints and is cut, without opening label software

#### Scenario: Printer not found

- **WHEN** no printer answers
- **THEN** the tool asks for its IP address and remembers it after a successful connection

### Requirement: No personal values in the repository

Committed labels SHALL NOT contain local values. Labels that need one SHALL take it from a gitignored file.

#### Scenario: Value is missing

- **WHEN** no local value is set
- **THEN** the label is drawn with its generic text
