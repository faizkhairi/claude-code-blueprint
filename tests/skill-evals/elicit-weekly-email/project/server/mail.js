const transport = require('./transport');

exports.send = (to, subject, text) => transport.sendMail({ to, subject, text });
