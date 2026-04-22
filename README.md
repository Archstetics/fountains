# Fountains 💧

**Fountains** is a cross-platform mobile application concept developed using **Flutter**. This project was created as a case study for a Bachelor's thesis focused on front-end development and Human-Computer Interaction (HCI) within navigation systems.

The app is based on academic backend specifications designed to simulate an urban navigation ecosystem where users can locate and manage public drinking fountains.

## 👤 My Role
I was responsible for the entire **HCI (Human-Computer Interaction) cycle** of the project, which included:
* **UI/UX Design:** Creating high-fidelity interactive prototypes in **Figma**.
* **User Testing:** Conducting tests to refine the interface and improve usability.
* **Front-end Implementation:** Developing the final application in **Flutter**, ensuring a faithful translation from design to code.

## 🚀 Key Features
The application allows users to interact with a network of water fountains in real-time:
* **Interactive Map:** Geolocated visualization of all nearby fountains.
* **Smart Ranking:** A dynamic list of fountains ranked by proximity to the user.
* **Real-time Status:** View details such as exact location and operational status (Good/Faulty).
* **Navigation:** Integration with routing services to guide the user to a selected fountain.
* **Crowdsourcing:** Features to add new fountains, remove obsolete ones, or report malfunctions.

## 🛠️ Tech Stack
* **Framework:** Flutter (Dart)
* **Design & Prototyping:** Figma
* **Routing & Maps:** Open Route Service (ORS)
* **Data Management:** Client-side architecture using Mock Data (based on predefined backend specs).

## 📸 Screenshots
| Map View | Labels | Fountains Near Me | Fountains Specs | Navigation | Add Fountain |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ![Map Screenshot](./screenshots/fountains.png) | ![UI Labels Screenshot](./screenshots/labels.png) | ![Near Me Screenshot](./screenshots/nearme.png) | ![Fountain Specs Screenshot](./screenshots/fountain.png) | ![Navigation Screenshot](./screenshots/navigation.png) | ![Add Fountain Screenshot](./screenshots/add.png) |

## ⚙️ Installation & Setup
Since this is a front-end focused concept, the app runs entirely client-side. To enable navigation features, you need to provide your own API Key:

1. Obtain a free API Key from [Open Route Service](https://openrouteservice.org/).
2. Paste the key into the following file:
   `lib/utils/constants.dart`
3. Run the project:
   ```bash
   flutter run
