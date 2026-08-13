# Spreadsheet & Data Toolkit (Portable)

This package contains an integrated suite of portable Python applications designed for fast, secure data file conversion without requiring any system installation.

![](assets/img/img001.png)

---

## 📁 File Structure

Maintain the folder structure as follows to ensure proper operation of the Main Panel and individual tools:

```text
Converter_Folder/
│
├── env01/                            # Embedded portable Python environment folder (essential)
├── assets/                           # Interface icons and visual elements
│   ├── convert-3d-cube-svgrepo-com-1.svg
│   ├── recovery-convert-svgrepo-com-3.svg
│   └── recovery-convert-svgrepo-com-4.svg
│
├── APP.bat                           # Main Panel Launcher
├── app.py                            # Main Panel Source Code
│
├── criar_env_portatil.bat            # 1-click automation to generate the env01 environment
├── criar_env_portatil.ps1            # PowerShell script that downloads and builds portable Python
│
├── requirements.txt                  # Project dependencies (pandas, openpyxl, etc.)
│
├── tools/                            # Individual conversion tools
│   ├── Converter_xlsx_para_csv.py    # Converter: Excel to CSV
│   ├── Converter_xlsx_para_csv.bat   # Launcher: Excel to CSV
│   ├── Converter_csv_para_xlsx.py    # Converter: CSV to Excel
│   ├── Converter_csv_para_xlsx.bat   # Launcher: CSV to Excel
│   ├── Converter_xlsx_para_sqlite.py # Converter: Excel to SQLite Database
│   └── Converter_xlsx_para_sqlite.bat# Launcher: Excel to SQLite Database
```

---

## 🚀 How to Run the Applications

No installer required. The Python environment and its dependencies run directly from the folder:

1. **Extract the folder:** Unzip the compressed package (`.zip`) to your Desktop, Documents folder, or a USB drive.
2. **Open the Main Panel (Recommended):**
   - Double-click [APP.bat](APP.bat). This opens the integrated launcher where you can start any of the three tools by clicking **`ABRIR APLICATIVO`**.
3. **Direct Launch:**
   - You can also open any utility directly by double-clicking its respective `.bat` file located in the `tools/` folder.

---

## ⚡ Portable Environment Automatic Generator

The package includes a 1-click automation system to recreate or generate new, fully portable, self-contained Python environment folders:

* **[criar_env_portatil.bat](criar_env_portatil.bat)**: Batch executable to launch via double-click in Windows Explorer.
* **[criar_env_portatil.ps1](criar_env_portatil.ps1)**: PowerShell script that executes the full setup workflow.

### What the scripts do automatically:
1. **Official Download:** Downloads official Python 3.13 Embeddable and the `tcltk.msi` GUI component directly from [Python.org](https://www.python.org/ftp/python/) FTP servers.
2. **Pip Download:** Downloads the official `get-pip.py` installer maintained by PyPA.
3. **Isolated Extraction:** Extracts Python directly into the target directory (`env01`).
4. **Tkinter Setup:** Extracts and organizes GUI DLLs (`_tkinter.pyd`, `tcl86t.dll`, `tk86t.dll`, `zlib1.dll`) and theme libraries (`tcl8.6` and `tk8.6/ttk`).
5. **Path Configuration:** Generates a clean ASCII `python313._pth` file enabling `DLLs`, `Lib`, `site-packages` folders, and `import site`.
6. **Host Isolation Setup:** Generates a custom `sitecustomize.py` file that prevents the environment from loading global Python packages installed in the host computer's `%APPDATA%` directory, guaranteeing a 100% clean and portable runtime.
7. **Native Pip Installation:** Executes `pip` installation directly inside the isolated environment.
8. **Cleanup:** Automatically deletes all temporary download files (`.zip`, `.msi`, `.py`) from disk upon completion.

---

## 🛠️ How to Use the Interface

All interfaces operate similarly and intuitively:

1. **Select the folder:** 
   - Upon startup, tools automatically point to the folder where they are saved.
   - To select another folder with files, click the **`Browse...`** button and choose your desired directory.
2. **Specific Settings:**
   - For the SQLite converter, you can also specify the final database file name in the text field (e.g., `mydb.db`).
3. **Automatic Scan:**
   - The application lists all compatible files found in the selected folder on screen.
4. **Conversion:**
   - Click the blue action button at the bottom of the window to start batch conversion.
   - Newly converted files are instantly generated in the same folder as the original files.

---

## 💡 Operational Details

### 📄 Excel to CSV Converter
* **Multiple Sheets:** If an Excel file contains more than one worksheet, the tool saves each as a separate CSV file named `FileName_SheetName.csv`.
* **Formatting:** All fields in the output CSV are enclosed in double quotes, preserving text formatting and special characters.

### 📊 CSV to Excel (XLSX) Converter
* **Encoding Intelligence:** Automatically detects CSV file encoding (such as UTF-8, Latin-1, CP1252, etc.) and delimiter character, allowing import of any valid CSV format.
* **Single Sheet Output:** Every converted file generates an Excel file with a single sheet, which is always named exactly **`Sheet1`**.

### 🗄️ Excel to SQLite Converter
* **Integrated Pipeline (XLSX > CSV > SQLite):** The app runs the same strict formatting routine as the XLSX to CSV converter, saving data to temporary CSV files in the project folder.
* **Database Import:** Reads the newly created CSV files and inserts them as tables into the selected SQLite database. If the original spreadsheet has multiple worksheets, each sheet is mapped to a separate table in the database (e.g., `Dim_Client_data` and `Dim_Client_Sheet1`).
* **Safe Cleanup:** After importing tables, the application **deletes only the temporary CSV files generated during that execution**. No pre-existing CSV files in the user's folder will be deleted or modified.


