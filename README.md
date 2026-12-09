# README

| GATHER Links & Badges              |                                                                             |
|------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| GATHER Documentation      | [![Documentation Status](https://readthedocs.org/projects/gather-documentation/badge/?version=latest)](https://gather-documentation.readthedocs.io/en/latest/?badge=latest)      |
| License                | [![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg)](https://raw.githubusercontent.com/UW-Hydro/VIC/master/LICENSE.txt)                                                              |
| Widget Testing                   | ![Testing Status](https://img.shields.io/badge/Code%20Coverage-79%25-success?style=flat) |
<!-- | Current Release DOI    | [![DOI](https://zenodo.org/badge/7766/UW-Hydro/VIC.svg)](https://zenodo.org/badge/latestdoi/7766/UW-Hydro/VIC) | -->

----------

## Table of Contents

- [GATHER APP](#gather-app)
  - [Table of Contents](#table-of-contents)
  - [About](#about)
  - [Overview](#overview)
  - [Key Features](#key-features)
  - [Tech Stack](#tech-stack)
    - [Components](#components)
  - [Testing Framework & Methodology](#testing)
  - [Open Source](#open-source)
  - [License](#license)
  - [Help and Support](#help-and-support)

## About

This repository serves as the public source code repository of Gather, a community weather data collection application that is a component of the larger [CoS-IT-FloWS](https://cos-it-flows-documentation.readthedocs.io/en/latest/) system. You can read the Gather Documentation [here](https://gather-documentation.readthedocs.io/en/latest/).

Gather as part of the [Community Sourced Impact Based Flood Forecast and Early Warning System](https://cos-it-flows-documentation.readthedocs.io/en/latest/), termed CoS-IT-FloWS that is being developed at EQUINOCT Community Sourced Modelling Solutions, hereafter referred to as EQUINOCT, under the UNICEF Office of Innovation's Venture Capital Fund that supports and guides their inaugural climate cohort of 8 startups from around the world to build Open Source technological solutions for sustainable climate action. All development activity for this application is coordinated through the [Gather github page](https://github.com/COS-IT-FLOWS/Gather), where you can also find all archived, current, beta, and development versions of the application.

## Overview

EQUINOCT is an early stage tech start-up formed in July 2020, that aims at building community data portals in data scarce regions that can facilitate real-time visualization, analysis,monitoring, and impact-based early warnings of climate change impacts using data sourced from communities through building local community partnerships.

Gather is a community weather data collection application. This app is developed for community members to conveniently enter and record the weather data (such as rainfall and groundwater levels) of their locality. This then serves as hyper local input data used in       CoS-IT-FLoWS, for enhanced reliability and accuracy in the flood forecast and early warning system.Gather is a user-centered application with features developed to increase the ease of data recording.

## Key Features

- **User Registration and Authentication** : New Users can Sign Up through Mail or Google Account and enter their details. Once their account is registered, Login is facilitated through User's Phone Number and authenticated.

- **Data Entry** : The user is prompted to record data in any of these categories:

    1. Rainfall
    2. River
    3. Well Water
    4. Tidal

  The data can either be entered manually or through capturing/uploading an image.

- **Image Processing** : To extract and record rainfall and water data from user captured/uploaded images.

- **Interactive Map Visualization** : High level weather insights from CoS-IT-FLoWS dashboard along with location tags at user's previous geographical points of data entry.

- **User Friendly UI** : Simple, intuitive and comprehensible UI designed centering beginner level users from local communities.

## UI Screenshots (Modern Redesign, iOS & Android Support)

| Authentication & Sign In | Email Sign-In Sheet | Phone OTP Verification |
| :---: | :---: | :---: |
| ![Login Screen](./docs/screenshots/01_login_screen.png) | ![Email Sign-In](./docs/screenshots/02_email_signin_sheet.png) | ![OTP Verification](./docs/screenshots/03_otp_screen.png) |

| Home Dashboard | Navigation Drawer | Observation Entry Sheet |
| :---: | :---: | :---: |
| ![Home Dashboard](./docs/screenshots/04_home_dashboard.png) | ![Navigation Drawer](./docs/screenshots/05_drawer_menu.png) | ![Rainfall Entry Sheet](./docs/screenshots/06_rainfall_entry_sheet.png) |

| Extreme Weather / Hazard Report | Observer Profile | Notifications |
| :---: | :---: | :---: |
| ![Hazard Report](./docs/screenshots/07_hazard_report_screen.png) | ![User Profile](./docs/screenshots/08_profile_screen.png) | ![Notifications](./docs/screenshots/09_notifications_screen.png) |

| Contact Us | About Us |
| :---: | :---: |
| ![Contact Us](./docs/screenshots/10_contact_us_screen.png) | ![About Us](./docs/screenshots/11_about_us_screen.png) |

## Tech Stack

![diagram](./gather.png)

### Components

1. MapLibre - Mapping Library
2. Flutter - Mobile UI Framework
3. Supabase - App Development and Backend Services, used for Database and User Registration/Authentication
4. Twilio Messaging Service - Messaging API (Uses Abstraction Layer to be included as part of Open Source)
5. Flutterflow - Rapid Application Prototyping

![diagram](./app_flow.png)

## Testing Framework & Methodology

Since this is a flutter application, we are utilising 2 techniques for testing:
1. Widget Testing: Testing individual widgets, both big and small, using flutter's inbuilt testing framework
2. Integration Testing: Using mobile.dev & maestro to perform end-to-end testing.
The current widget testing test coverage can be viewed at the top of this page. We have integrated a GitHub Action to automate the process on every push. We are also looking into integrating the end-to-end testing into the CI/CD pipeline.

## Open Source

We encourage any users who have modified (or would like to modify) Gather, either to fix bugs or develop new features, to contact us and coordinate development work with us. The Gather App source code is archived in Git and is publicly available through GitHub. To access the source code, visit GitHub, create an account, and visit [github.com/COS-IT-FLOWS/Gather](https://github.com/COS-IT-FLOWS/Gather).

Gather is an open source development application and is released under the terms of the [MIT License](./LICENSE.md).

Instructions for using Git and GitHub to access the Gather code and contribute changes are here:

[Working with GIT and GitHub](https://gather-documentation.readthedocs.io/en/latest/UserGuide/)

By placing the original source code archive on GitHub, we hope to encourage a more collaborative development environment. A guide on [how to contribute](./CONTRIBUTING.md) your changes to the application can be found on the git page. The most stable version of the system is in the main branch, while beta versions of releases under development can be obtained from the development branches of this repository.

## License

Gather is released under the [MIT License](./LICENSE.md). See the `License` file for more information.

The Gather [documentation](https://gather-documentation.readthedocs.io/en/latest/) content is licensed under a [Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/).

![CC BY-SA 4.0](https://i.creativecommons.org/l/by-sa/4.0/88x31.png)

## Help and Support

If you have any questions, feedback, or suggestions, please feel free to reach out to us at <team@equinoct.com>. You can raise an issue in the issue tracker.
