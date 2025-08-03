import { getBookingById } from "./utils/db.js";

export const handler = async (event) => {
  const id = event.pathParameters?.id;
  if (!id) {
    return {
      statusCode: 400,
      body: JSON.stringify({ error: "Booking ID is required" }),
    };
  }

  const booking = await getBookingById(id);
  if (!booking) {
    return {
      statusCode: 404,
      body: JSON.stringify({ error: "Booking not found" }),
    };
  }

  return {
    statusCode: 200,
    body: JSON.stringify(booking),
  };
};
