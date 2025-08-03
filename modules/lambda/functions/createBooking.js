import { v4 as uuidv4 } from "uuid";
import { saveBooking } from "./utils/db.js";
import { sendConfirmationEmail } from "./utils/email.js";

export const handler = async (event) => {
  const { name, email, datetime } = JSON.parse(event.body || "{}");

  if (!name || !email || !datetime) {
    return {
      statusCode: 400,
      body: JSON.stringify({ error: "Missing required fields" }),
    };
  }

  const bookingId = uuidv4();
  const token = uuidv4();
  const business = "My Business";

  const booking = {
    PK: `booking#${bookingId}`,
    name,
    email,
    datetime,
    business,
    token,
    createdAt: new Date().toISOString(),
  };

  await saveBooking(booking);
  await sendConfirmationEmail({ to: email, name, datetime, business, token });

  return {
    statusCode: 201,
    body: JSON.stringify({ bookingId }),
  };
};
