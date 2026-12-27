# Flutter shared widgets

Follow the [application layout guidance](../AGENTS.md) and the rules inherited from the Android app and repository.

- `lib/widgets/language_switch.dart`: `LanguageDropdown` is shared by activation, Settings and the Phase 0 checks. Anchor the menu under the current language and arrow at the trailing end of the label row in both directions. Show each language in its own script, mark the active option with a check and the selected accessibility state, and apply and persist a selection immediately through `AppSettings`.
- The original Phase 1 language controls remain documented for design traceability. The sign-in `LanguageToggle` showed the other language. The settings `LanguageSettingTile` ("زبان · Language", current language and arrow) opened `showLanguageSheet` with 76 dp rows ("اردو / Urdu", "English / انگریزی"), an active teal border, light teal fill, filled radio and tick. The change took effect after **Save**, and closing kept the language. Urdu alongside Latin was a quarter larger (`_besideLatin`).
- `lib/widgets/`: the shared kit.
  - `LargeButton`
  - `AppTextField` (optional leading `icon`; `obscureText` adds the show/hide eye; `code` for an activation or reply code: large, spaced, centred; `maxLength` without a counter; Latin text lines up on the right in Urdu), `VitalField` (numbers and unit always left to right; digits and up to `decimals` decimals; a keystroke that does not fit is ignored; `card: true` is the final design's vital card with the label inside, a large number, `headerTrailing` and `footer`, and a teal border while typing, red while its value has an error), `CheckboxField`, `DropdownField`.
  - `NumberField` (whole numbers without a unit, digits only, left to right, optional `icon`)
  - `RiskChip` with `RiskLevel`
  - `CurvedHeader` and `HeaderIconButton` (`curved_header.dart`): the final design's teal header with rounded bottom corners, back button (or a close button with `close`, for the wizards and the pulse counter), title, subtitle, actions (the settings gear) and room for a card that overlaps it. Every screen uses it; there are no plain app bars outside the Phase 0 checks.
  - `OfflineStatusBar`, and `LiveStatusBar`, which follows `AutoSync` and counts the waiting records itself; `compact: true` is the small chip in a wizard's header
  - `app_cards.dart`: `SectionHeading` (dark heading above a group of cards), `SectionCard`, `InfoRow`, `SyncStatusChip`, `StatusPill`, `NoticeCard` (`NoticeTone`: info grey, attention amber, problem red, success green), `InfoPanel` (soft teal explanation under a form), `EmptyNote` (an empty list), `InitialAvatar`
  - `pin_pad.dart`: `PinDots`, `PinKeypad` and `PinEntry` (six digits, left to right in both languages)
  - `emergency_call_button.dart`: "Emergency: call supervisor"; a list when the area has several supervisors
  - `GpsCapture` (M2 FE-3): records a position with its status and the reason it failed
  - `syncStatusText()`: the words for waiting, refused and held records
  - `EmergencyBanner` (M5 FE-2, `emergency_banner.dart`): in `app.dart` above every unlocked screen while an alert is open
  - `value_check_dialog.dart`: corrects BP, temperature and danger signs before the rules run again
  - `clinical_text.dart`: the words for danger rules, risk flags and referral risk factors; use it instead of a new switch
