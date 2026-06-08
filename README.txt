A lightweight Bash script designed for Open Source Intelligence (OSINT) gathering. The script automatically detects the active URL from a focused browser window, captures a PDF snapshot of the webpage, extracts hyperlinks, downloads hosted media, and parses embedded metadata (EXIF data) from the acquired files.

Features

• Active Browser Integration: Uses xdotool to automatically read the current URL from focused instances of Google Chrome, Mozilla Firefox, Brave, or Chromium.
• PDF Snapshot Generation: Utilizes wkhtmltopdf to create an offline PDF archive of the target webpage.
• Link Extraction: Scrapes and isolates all unique HTTP/HTTPS hyperlinks found within the raw page source.
• Media Harvesting: Automatically downloads hosted images, audio, video, and documents (.jpg, .png, .gif, .mp3, .mp4, .pdf, etc.).
• Metadata Extraction: Runs exiftool against all downloaded assets to generate a consolidated metadata report.
• Structured Output: Generates a timestamped, domain-specific directory for every investigation.

Requirements & Dependencies
The script features an automatic dependency installer for Debian/Ubuntu (apt) and Arch Linux (pacman) systems. If you are running another distribution, you must manually install the following packages:

• xdotool (for browser automation).
• xclip or xsel (for clipboard management).
• wget (for downloading web assets).
• wkhtmltopdf (for PDF rendering).
• exiftool (for metadata parsing).

Installation & Usage
Clone or save the script to your local machine as osint_scraper.sh.

Make the script executable:

Bash
• chmod +x osint_scraper.sh
Run the script:
• Ensure your target browser window is currently open and in active focus before initiating the script in your terminal.
./osint_scraper.sh
Output Structure
• Upon completion, a new directory will be created using the following format: ./OSINT_[Domain]_[Timestamp]/.

Inside, you will find:

Plaintext
├── OSINT_example.com_20260607_225600/
│   ├── target_url.txt           # The captured URL
│   ├── webpage_snapshot.pdf     # PDF archive of the site
│   ├── example.com - Hyperlinks.txt # Scraped list of outgoing URLs
│   ├── Metadata.txt             # Consolidated EXIF/metadata report
│   └── media/                   # Directory containing all downloaded assets

Legal Disclaimer
1. Liability Exclusions and "As-Is" Provision
This software is provided by the copyright holders and contributors "as is" and any express or implied warranties, including, but not limited to, the implied warranties of merchantability and fitness for a particular purpose are disclaimed.

In no event shall the Developer or contributors be liable for any direct, indirect, incidental, special, exemplary, or consequential damages (including, but not limited to, procurement of substitute goods or services; loss of use, data, or profits; or business interruption) however caused and on any theory of liability, whether in contract, strict liability, or tort (including negligence or otherwise) arising in any way out of the use of this software, even if advised of the possibility of such damage.

2. User Responsibility and Lawful Use
The user assumes all responsibility for the actions performed utilizing this tool. The Developer assumes no liability and is not responsible for any misuse, unauthorized scraping, copyright infringement, or violation of local, national, or international laws perpetrated by the user. It is the sole responsibility of the user to ensure they have explicit permission or legal authorization to scrape, download, or analyze target domains and assets.