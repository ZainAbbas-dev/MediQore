const mobile = /^03[0-9]{9}$/;
const landline = /^0[24-9][0-9]{8,9}$/;
const formattedPhone = /^\+?[0-9](?:[ -]?[0-9])*$/;

export const mobilePhoneError = 'Enter an 11-digit Pakistani mobile number starting with 03, like 03012345678.';
export const contactPhoneError = 'Enter a Pakistani mobile number like 03012345678 or a landline like 0511234567.';

// Keep the leading zero. Empty means the optional field was cleared, and null
// means the input did not match a supported number.
export function normalizePhone(value, { allowLandline = false } = {}) {
  const input = value.trim();
  if (!input) return '';
  if (input.length > 24 || !formattedPhone.test(input)) return null;
  const number = input.replace(/[ -]/g, '').replace(/^\+92/, '0');
  if (mobile.test(number) || (allowLandline && landline.test(number))) return number;
  return null;
}
