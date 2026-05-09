# Graphing Calculator

A Flutter graphing calculator with a glossy Frutiger Aero inspired interface.

## Features

- Graphs equations written in terms of `x`
- Supports panning, zooming, and resetting the graph view
- Parses common math syntax, including implicit multiplication such as `2x`
- Supports functions such as `sin`, `cos`, `tan`, `sqrt`, `abs`, `ln`, `log`, `min`, `max`, `pow`, and more
- Runs as a standard Flutter project across supported Flutter platforms

## Project Structure

```text
lib/
  main.dart                         App entry point
  app.dart                          MaterialApp configuration
  screens/
    graphing_calculator_screen.dart Main calculator screen and state
  widgets/
    aero_backdrop.dart              Background styling
    control_panel.dart              Equation input and graph controls
    glass_panel.dart                Shared panel styling
    graph_panel.dart                Graph canvas container
  painters/
    graph_painter.dart              Custom graph drawing logic
  models/
    graph_function.dart             Shared graph function type
  utils/
    expression_parser.dart          Equation parser and evaluator
```

## Getting Started

Install Flutter, then run:

```sh
flutter pub get
flutter run
```

## Verify

```sh
flutter analyze
flutter test
```

## GitHub Upload

The `github/` folder is intended to contain the clean project copy for upload.
It includes the source code, Flutter platform folders, tests, configuration,
and this README.
