# Simple Calculator

This repository contains a DevEco Studio HarmonyOS app written with ArkTS.

The app implements a simple calculator for Lab2. It supports the four basic
operations, decimal input, sign toggling, percent conversion, delete, clear,
and a small calculation history line.

## Features

- HarmonyOS Stage model project.
- ArkTS UI implemented in `entry/src/main/ets/pages/Index.ets`.
- Calculator logic implemented without `eval`.
- Addition, subtraction, multiplication, division, decimal input, sign toggle,
  percent, delete, and clear.

## Command Line Tools

This machine has DevEco Studio command line tools configured:

```bash
ohpm --version
hvigor --version
hdc -v
```

## Build

Install project dependencies:

```bash
ohpm install
```

Build the HAP:

```bash
hvigor assembleHap
```
