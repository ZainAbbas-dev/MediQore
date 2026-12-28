# MediQore user guide

Short notes for the people who use MediQore, written module by module as each one is finished (roadmap, Definition of done: "Short note added to the user guide"). Phase 1 covers Modules 1, 2 and 3 on the LHW app and the Module 10 base on the portal. All examples use synthetic data (LI-10).

The app is in Urdu by default; the Urdu button labels are given with their English meaning. The language can be changed at any time in the settings (gear icon → **زبان · Language** → choose **اردو / Urdu** or **English / انگریزی** → **محفوظ کریں** (Save)), and the choice is kept.

## LHW app

### Module 1: activation, PIN and emergency call

- **First time on a phone (needs the internet):** type your LHW ID, your password and the activation code your admin gave you, then tap **فون فعال کریں** (activate phone). The code works once, on one phone, for 48 hours. Then choose a six-digit PIN and type it again. The app downloads your area's records.
- **Every day:** type your PIN. It works without the internet.
- **Wrong PIN** — After the first wrong PIN, the screen shows “Wrong PIN. 2 attempts left.” After the second it shows “Wrong PIN. 1 attempt left.” The third and each later wrong PIN start a 30-second countdown. A correct PIN unlocks the app and resets the count. The emergency call still works during the countdown.
- **Forgot your PIN:** tap **پن بھول گئیں؟**. Tap **سپروائزر کو کال کریں** (Call supervisor) beneath the reset code. Read the 6-digit reset code aloud and enter the 8-digit reply code your supervisor reads back. Choose a new PIN and keep it private. The app checks the reply offline and keeps your records.
- **Emergency** — Tap **ایمرجنسی: سپروائزر کو کال** (call the supervisor) on the lock screen, including during a PIN countdown. The app checks for the latest number before opening the dialer. If the server is unreachable or slow to respond, the app uses the last saved number.
- **Auto-lock:** after 10 minutes without a touch the app locks; type the PIN again.
- **Sign in again:** after your admin resets your password, the app asks for the new password once, at the next sync. Your PIN and records stay.
- **Deactivated account:** at the next connection the app locks and explains why. Ask your admin.

### Module 2: registering a pregnant woman

- On the home screen tap **نیا اندراج** (new registration). The form has four steps; **اگلا قدم** (next step) checks each one.
  1. Her name, age, husband's name and contact number.
  2. The pregnancy month (tap a number from 1 to 9).
  3. Her home: the same home as a woman already registered, or the village and address. For a new home, enter its number, village and address, then use **مقام محفوظ کریں** (record location) to save its GPS position.
  4. Earlier pregnancies, C-sections and stillbirths (the − and + buttons), and any known illness.
- **اندراج محفوظ کریں** (save registration) gives her patient ID, for example `LHW-00001-03-0007` (her LHW ID, the phone's activation number, then her number). It works without the internet. Then open her file, register another woman, or **ہوم پر جائیں** (go to home).
- The X at the top of the form closes it without saving.
- Her file shows the risk factors from her history, for example "Previous C-section". They are for information and do not change a risk colour.
- **رجسٹرڈ خواتین** (registered women) lists them by village, or **قریب ترین پہلے** (nearest first) by distance from where you stand; search by name, ID or village.

### Module 3: a home visit

- In her file tap **نیا وزٹ** (new visit). The visit has three steps.
  1. **Measurements:** BP, weight, temperature and pulse are required. If the BP machine shows no pulse, tap **30 سیکنڈ گنیں** (count for 30 seconds) and press **دھڑکن** (beat) at every beat; the app doubles the count. Blood sugar is optional; if you enter it, choose mmol/L or mg/dL, glucometer or lab report, and the day it was measured.
  2. **Signs:** fetal movement, anaemia signs, swelling, bleeding, fever and urine symptoms.
  3. **Danger signs:** answer yes or no for each of the six pictures. A yes turns the card red. The result is decision support only; follow the emergency protocol and your supervisor's advice.
- An unusual value (for example a very high BP) asks you to check it: **درست کریں** (correct it) or **جی ہاں، محفوظ کریں** (yes, save).
- With a blood sugar reading, say if she was fasting (**کیا یہ خالی پیٹ کی شوگر ہے؟**). Leave it empty if you do not know.
- **وزٹ محفوظ کریں** (save visit). It works without the internet.

### Sync: sending records to the server

- Records are saved on the phone first, encrypted. They are sent on their own when there is internet: while the app is open, as soon as the network returns, and in the background when the app is locked or closed.
- The card on the home screen shows whether the phone is online, how many records wait, and when it last synced. **ابھی سنک کریں** (sync now) sends at once.
- If records have waited for a day, the home screen reminds you to sync today. Records only on the phone are lost if the phone is lost, so sync every day (LI-8).
- A visit marked "waiting for the supervisor" was held because the woman already had a visit that day; your supervisor decides, and the phone shows the decision after the next sync.
- If the server refused a record, the home screen says so. The record stays on the phone and is sent again at every sync; tell your supervisor.

### Module 4: the risk result

- After you save a visit, the phone shows the risk result at once, without the internet: **سبز** (Green), **پیلا** (Yellow) or **سرخ** (Red).
- **وجہ** (reason) says why: the danger sign you recorded, or what the AI model saw in her readings.
- **An Emergency** always comes from a danger sign. The emergency screen opens by itself: see Module 5.
- **Red without an Emergency** comes from the AI model: a health facility should see her soon. Your supervisor sees the case after the next sync.
- **حالیہ وزٹ میں خطرہ** shows her last three visits and whether the risk is going up, staying the same or going down. A warning appears when it has gone up slowly.
- **الگ نشانیاں** (separate flags), such as a previous C-section or swelling, do not change the colour.
- "AI جائزہ دستیاب نہیں" means that only the danger signs were checked, for example because her age was not recorded.
- To see a result again, tap **خطرے کا نتیجہ دیکھیں** on the visit in her file.
- The result only supports your decision. The final decision rests with a doctor or your supervisor.

### Module 5: emergency and referral

**Before your first emergency:** if Home asks for it, tap **اجازت دیں** (Allow) and allow SMS, calls and notifications.

- **The emergency screen** opens with an alarm when a visit has a danger sign. It shows the sign and its value. If a value was typed wrong, tap **تبدیل کریں** (Edit); if it is right, tap **درست ہے** (Correct).
- **Internet, SMS, Call:** use any of them, in any order, or **سب بھیجیں** (Send all). Without internet, use SMS or Call. SMS and calls use your own SIM and credit. The SMS has her patient ID, not her name.
- **"الرٹ ابھی نہیں پہنچا"** (not yet delivered) stays until one option is confirmed. If one fails, use another or try again. If nothing works, take her to the nearest hospital.
- When the supervisor answers your call, tap **سپروائزر سے بات ہو گئی** (Supervisor reached). If the supervisor uses the portal, the answer appears by itself when you have internet.
- **No answer in time** (15 minutes, unless your area has another limit): the phone reminds you. Call or SMS the secondary contact yourself; the app never does it for you.
- The back button only makes the screen small. The red bar stays on top until you close the emergency with a reason.
- **Referral:** tap **ریفرل بھیجیں**. Her details and the nearest hospital are filled in; you can choose another hospital, call it and set a follow-up date.
- **After the referral:** her file shows that it waits for a result. Ask whether she went and what happened, and record it.
- The safety steps on the screen still wait for the Clinical Advisor's review. Follow your training.

### Module 6: the pregnancy journey

Open her file and tap **حمل کا سفر** (Pregnancy journey).

- **ANC visits:** the app plans her visits from the expected delivery date and marks each one completed, missed or coming. A home visit near the date completes it by itself. The phone reminds you two days before, and Home warns you about missed visits.
- **TT vaccination:** record a dose with its date. The app works out when the next one is due.
- **Iron and folic acid:** once a day at most, ask whether she takes each one daily and record her answers. The bars show how often the answer was yes.
- **Health report:** tap to scan a printed report with the camera or choose a picture. The phone reads it without internet. Compare every value with the paper. Confirm or correct those marked **براہ کرم دیکھ لیں** (Please check) before you save. Type the values of handwritten or Urdu reports yourself. The picture stays locked inside the app, not in the gallery.
- **Haemoglobin (Hb)** from a checked report shows the anaemia level with its date. It does not change the risk colour.
- **Trends:** a graph for each vital. A warning appears when a value rose over the last three visits and is near its limit.
- **Progress report (PDF):** needs the internet, and her records must be synced. Share it with her or the hospital.
- **When the pregnancy ends,** record what happened, the date and the place. After a live birth, add each baby. This closes her file and stops its reminders. If the mother died, your supervisor sees the case for review.
- **If a child dies later,** mark the child as deceased, and the app stops asking for the child's visits.

## Supervisor and admin portal

Open the portal address in a browser (it can be installed as an app from the browser menu) and sign in with your username and password.

### Supervisors

- **Dashboard:** registered women, visits this week, LHWs synced today and sync conflicts to review; the households with GPS on the map; and each LHW's activity (last sync, women, visits, referrals completed and overdue, missed ANC visits, last visit, last sign-in). An LHW who has not synced for 2 days or more is highlighted. Filter by district, Union Council, LHW and period; the page refreshes when field data syncs, with a five-minute fallback and a **Reload** button.
- **Dashboard, child health:** the polio campaign panel shows households visited, children vaccinated, refusals, homes not available and children with no OPV dose recorded; the nutrition panel shows how many children were screened and found SAM, MAM, underweight or stunted.
- **Map:** a numbered circle groups nearby households and takes the colour of the highest risk among them. Select it to zoom in. Very large areas show the high-risk households first.
- **Registered women:** the women in your areas with their pregnancy file and history. Click the visit count to see her visits. The list also shows her ANC visits (done and missed), her latest haemoglobin and how the pregnancy ended. A maternal death is marked **Needs your review**; tick **Maternal deaths to review**, or open the card on the dashboard, to see only those. Long lists show one page at a time.
- **Sync conflicts:** a visit held because the same woman already had a visit that day, next to the stored one with the differences highlighted. Keep both, keep the stored visit, or keep the new one.
- **PIN reset codes (assigned supervisor):** confirm the LHW’s identity on the call and choose her account. Type the 6-digit reset code from her phone and read the 8-digit reply code back on the same call.
- **Dashboard and Alerts.** Use the map layer selector to see household risk, high-risk clusters, immunisation coverage gaps or malnutrition hotspots. Recent emergencies show the LHW, recorded danger signs and contact attempts. Use **Acknowledge** from the dashboard or the Alerts page. Use **Turn on web notifications** when the portal offers it. On iPhone, add the portal to the home screen first.
- **Children and Polio campaigns.** Review immunisation coverage, the Penta-1 zero-dose list, children with no recorded OPV dose, nutrition screenings and campaign follow-up by area and period.
- **LHW activity.** The previous completed week is assessed after the phone completes another records sync. Use **Manage excluded weeks** to mark leave or campaign weeks.
- **Reports.** Choose a weekly or monthly report and an area, then download the generated PDF or Excel file. Each report has the maternal summary, high-risk cases, every emergency alert with its channels and acknowledgement, LHW activity, polio, immunisation and nutrition.

### Admins

Everything above, and under **Administration**:

- **LHW accounts:** add an LHW (the LHW ID and a password are shown once); **New activation code** for her phone (shown once, 48 hours); **Edit** to change her name, phone or area, reset her password or deactivate her.
- **Supervisors and Admin**, **Geography** (districts, tehsils, Union Councils and areas), **Hospitals** (hospitals and referral centres), **Roles** (what each role may do) and **Audit log** (every change, sign-in and sync conflict, with who and when).
- **Escalation contacts, Campaign rounds and Facilities.** Set contacts and reminder timing by area, assign a polio round to its target areas, and add a Nutrition Rehabilitation Centre under **Referral centres**.

Every new or changed phone number needs 11 digits in local format. Enter a Pakistani mobile number such as `03012345678` for LHWs, staff and the area supervisor. Facilities and secondary escalation contacts can also use an 11-digit Pakistani landline such as `04212345678`. The portal saves the leading zero and removes spaces and dashes.
