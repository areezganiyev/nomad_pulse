# ⚡ NomadPulse

NomadPulse is a premium minimalist and monochrome productivity dashboard designed specifically for digital nomads and freelancers. It integrates real-time time tracking, an agile task pipeline, and advanced analytics into a single, cohesive ecosystem.

---

## 🖤 Visual Concept (Stealth / Monochrome)
NomadPulse moves away from vibrant, complex Material 3 color schemes, adopting a **Premium Cyber-Stealth** architecture instead.
* **Background:** Pure Black (`#0A0A0A`) with Matte Black (`#121212`) grid elements.<p align="center">
  <table align="center">
    <tr>
      <td align="center" style="padding: 10px;">
        <img src="https://github.com/user-attachments/assets/9a4592f2-8a25-4f69-9d36-6a3c158081e1" width="260" alt="Tracker Screen">
        <br><sub><b>Time Tracker</b></sub>
      </td>
      <td align="center" style="padding: 10px;">
        <img src="https://github.com/user-attachments/assets/3697ecf8-6c48-4cdd-aafb-c4e68fed4f31" width="260" alt="Pipeline Screen">
        <br><sub><b>Task Pipeline</b></sub>
      </td>
      <td align="center" style="padding: 10px;">
        <img src="https://github.com/user-attachments/assets/16604f9b-a5fd-4b88-a43a-a78e6b62c704" width="260" alt="Analytics Screen">
        <br><sub><b>Analytics Dashboard</b></sub>
      </td>
    </tr>
  </table>
</p>

* **Accents:** Pure White (`Colors.white`) and minimalist silver-gray tones.
* **Typography:** Industrial, caps-locked headers with wide `letterSpacing` values for a high-end terminal aesthetic.

---

## 🛠️ Modules & Features

### 1. ⏱️ Time Tracker
* A minimalist live timer designed to track daily billable hours with zero distractions.
* Automatic archiving of work sessions into a local database.

### 2. 📋 Task Pipeline
* An Agile/Kanban-style task management workflow featuring **TO DO ↳ DOING ↳ DONE** stages.
* Responsive **Grid Layout** for tablets and **List Layout** for smartphones.
* Minimalist mono-tag priority indicators (Low, Medium, High).

### 3. 📊 Analytics Dashboard
* Weekly earnings visualized on a custom **Monochrome Bar Chart** powered by `fl_chart`.
* The current day dynamically highlights in pure white, while past/future days rest in a matte alpha blend.
* Dynamic, responsive summary cards showing Total Revenue and Hours Tracked.

---

## 🚀 Tech Stack & Architecture

* **Framework:** Flutter (Cross-platform support - iOS, Android, Web, Desktop)
* **State Management:** BLoC / Cubit (Clean, unidirectional data flow, and modular architecture)
* **Local Database:** Hive (High-performance, lightweight NoSQL key-value store)
* **Charts:** fl_chart (Customized for Material 3 type-safety and dark mode compatibility)

---

## 📦 Installation & Setup

Follow these steps to get the project running locally:

```bash
# 1. Clone the repository
git clone [https://github.com/areezganiyev/nomad_pulse.git](https://github.com/areezganiyev/nomad_pulse.git)

# 2. Navigate to the project directory
cd nomad_pulse

# 3. Fetch dependencies
flutter pub get

# 4. Run build runner (Required for Hive adapters generation)
flutter pub run build_runner build --delete-conflicting-outputs

# 5. Run the application
flutter run
