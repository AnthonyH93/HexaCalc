<img src="DeviceScreenshots/README/app-icon.png" alt="HexaCalc app icon" width="128">

# HexaCalc

A programmer calculator for iPhone and iPad, with separate hexadecimal, binary and decimal calculators, bitwise operations and 8, 16, 32 or 64-bit word sizes.

<a href="https://apps.apple.com/app/hexacalc/id1529225315"><img src="DeviceScreenshots/README/download-on-the-app-store.svg" alt="Download on the App Store" height="50"></a>

<p>
  <img src="DeviceScreenshots/README/hexadecimal.png" alt="Hexadecimal calculator" width="24%">
  <img src="DeviceScreenshots/README/custom-blue-binary.png" alt="Binary calculator in blue" width="24%">
  <img src="DeviceScreenshots/README/custom-purple-decimal.png" alt="Decimal calculator in purple" width="24%">
  <img src="DeviceScreenshots/README/calculation-history.png" alt="Calculation history" width="24%">
</p>

## About
HexaCalc is a three-tabbed programmer calculator for decimal, hexadecimal and binary for iOS, built in Swift with Xcode. It provides numerous operations and seamless conversion between the three tabs.

With a separate screen for each of the number systems users can focus on exactly what system they need - many of the apps currently on the app store with similar functionality have all three number systems on the same screen or they are severely outdated in terms of UI.

Switching tabs will result in instant conversion of the current value on the screen and will allow you to complete operations on that current number on the new screen.

The hexadecimal and binary calculators work with signed (two's complement) integers in the word size you choose: 8, 16, 32 or 64 bits. The decimal calculator will allow you to work with larger numbers even when the other two calculator screens show an error.

Tapping on the calculator output label causes the currently displayed number to be copied to your phone's clipboard. This works for any of the three tabs!

Note: All screenshots shown were taken on iPhone 17 Pro Max and 13-inch iPad Pro simulators.

## What's in the Code

HexaCalc is a UIKit app with a tab bar of calculators that share one value:

| Area | Where to look |
| --- | --- |
| Keeping one value in sync across the hexadecimal, binary and decimal tabs | [`StateController.swift`](HexaCalc/Model/StateController.swift), [`HexaCalcTabBarController.swift`](HexaCalc/View%20Controllers/HexaCalcTabBarController.swift) |
| The base class shared by every calculator: history, clipboard gestures and theming | [`CalculatorViewController.swift`](HexaCalc/View%20Controllers/CalculatorViewController.swift) |
| Two's complement arithmetic at 8, 16, 32 and 64-bit word sizes | [`WordSize.swift`](HexaCalc/Model/WordSize.swift) |
| Saving preferences with `NSSecureCoding` | [`UserPreferences.swift`](HexaCalc/Model/UserPreferences.swift), [`DataPersistence.swift`](HexaCalc/Model/DataPersistence.swift) |
| Alternate app icons that follow the chosen colour | [`SettingsSelectionViewController.swift`](HexaCalc/View%20Controllers/SettingsSelectionViewController.swift) |
| UI tests for every calculator and the settings | [`HexaCalcUITests`](HexaCalcUITests) |

## Build and Run

HexaCalc is developed with Xcode 26.

1. Clone the repository and open `HexaCalc.xcodeproj`.
2. Create `TelemetryDeck.xcconfig` in the repository root. It holds the app's analytics ID, so it isn't committed, and the project won't build without it. An empty ID works for local builds:

   ```bash
   echo "HexaCalcAppID =" > TelemetryDeck.xcconfig
   ```

3. Choose an iPhone or iPad simulator and run.

To run on a device, choose your own team under Signing & Capabilities and change the bundle identifier.

## System Requirements

This app is optimized to run and look amazing on all iPhones and iPads which are supported by iOS 15/iPadOS 15.

For iPads this includes support for both landscape and portrait modes as well as support for any multitasking screen size and Slide Over.

Slide Over | Side by Side
--- | ---
![HexaCalc in Slide Over next to Safari](DeviceScreenshots/README/ipad-slide-over.png) | ![HexaCalc side by side with Safari](DeviceScreenshots/README/ipad-side-by-side.png)

## Operations

### Hexadecimal Calculator
* Addition, subtraction, multiplication, division, modulus
* AND, OR, XOR, NOT
* 2's complement, left shift and right shift by any number of bits
* All clear, delete

### Device Screenshots for Hexadecimal Calculator

Hexadecimal Output | Yellow Hexadecimal Output | Teal Hexadecimal Output | Calculation History
--- | --- | --- | ---
![Hexadecimal output](DeviceScreenshots/README/hexadecimal.png) | ![Yellow hexadecimal output](DeviceScreenshots/README/custom-yellow-hexadecimal.png) | ![Teal hexadecimal output](DeviceScreenshots/README/custom-teal.png) | ![Calculation history](DeviceScreenshots/README/calculation-history.png)

### Binary Calculator
* Addition, subtraction, multiplication, division
* AND, OR, XOR, NOT
* 1's complement, 2's complement, left shift, right shift
* All clear, delete

### Device Screenshots for Binary Calculator

Binary Output | Orange Binary Output | Blue Binary Output
--- | --- | ---
![Binary output](DeviceScreenshots/README/binary.png) | ![Orange binary output](DeviceScreenshots/README/custom-orange-binary.png) | ![Blue binary output](DeviceScreenshots/README/custom-blue-binary.png)

### Decimal Calculator
* Addition, subtraction, multiplication, division
* Modulus, exponentiation, square root
* All clear, delete, plus/minus, dot

### Device Screenshots for Decimal Calculator

Decimal Output | Purple Decimal Output | Brown Decimal Output
--- | --- | ---
![Decimal output](DeviceScreenshots/README/decimal.png) | ![Purple decimal output](DeviceScreenshots/README/custom-purple-decimal.png) | ![Brown decimal output](DeviceScreenshots/README/custom-brown.png)

## User Customization

This app uses data persistence to implement saved user customization allowing each user to choose their customizations through a settings menu.

### Customization options
* 10 different system colours which change the colour of buttons and the app icon
* The ability to disable or enable any combination of calculator tabs allowing the user to focus on what is important for them
* The option to change the default calculator text colour from white to your selected colour
* A Liquid Glass style for the calculator buttons
* Options for the copy and paste clipboard gestures as well as the ability to disable them
* The option to override the default selected tab on app launch
* Turn calculation history on or off, and control the appearance of the calculation history button
* Ability to clear the local history

The settings menu also includes navigation to the About HexaCalc view which has links to the privacy policy and terms and conditions documents.

### Device Screenshots for Settings and Clipboard

Settings | Paste from Clipboard | Copied to Clipboard
--- | --- | ---
![Settings](DeviceScreenshots/README/settings.png) | ![Paste from clipboard](DeviceScreenshots/README/paste-from-clipboard.png) | ![Copied to clipboard](DeviceScreenshots/README/copied-to-clipboard.png)

## Future Development
There are many features that I would like to add to HexaCalc and these are some of the ones that I will look into implementing next:
- [ ] Localization
  * As of now, the app only supports English, it would be great to add support for many more languages
- [x] Improve the bit shift operations
  * Bit shifting is a common operation, but it is only implemented on the binary calculator and only with shifts of 1
  * Add X>>Y and X<<Y to both the binary and hexadecimal calculators
- [x] Modulo operator
  * The modulo operation would be a good addition to the hexadecimal/decimal calculators
- [x] History
  * Adding calculation history for each of the calculators
- [ ] Support for any number base
  * The app only includes binary, hexadecimal and decimal, more number bases could be added (such as octal)
- [ ] Full calculator customization
  * Add more optional calculator buttons and let users create their own layout with their desired operations

Thank you for looking at this project!
