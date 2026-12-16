const Joi = require('joi');

const mobile = /^03[0-9]{9}$/;
const landline = /^0[24-9][0-9]{9}$/;
const formattedPhone = /^\+?[0-9](?:[ -]?[0-9])*$/;

function pakistanPhone({ allowLandline = false } = {}) {
  return Joi.string().trim().max(24).custom((value, helpers) => {
    if (!formattedPhone.test(value)) return helpers.error('any.invalid');
    const number = value.replace(/[ -]/g, '').replace(/^\+92/, '0');
    if (mobile.test(number) || (allowLandline && landline.test(number))) return number;
    return helpers.error('any.invalid');
  }).messages({
    'any.invalid': allowLandline
      ? '{{#label}} must be an 11-digit Pakistani mobile number or landline'
      : '{{#label}} must be an 11-digit Pakistani mobile number starting with 03, like 03012345678',
  });
}

module.exports = pakistanPhone;
