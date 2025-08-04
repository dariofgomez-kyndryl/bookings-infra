import { getAvailableSlots } from "./utils/db.js";

export const handler = async () => {
  const slots = await getAvailableSlots();

  return {
    statusCode: 200,
    headers: {
      "Access-Control-Allow-Origin": "*", // o "http://localhost:3000"
      "Access-Control-Allow-Headers": "Content-Type",
      "Access-Control-Allow-Methods": "GET,OPTIONS"
    },
    body: JSON.stringify({ slots }),
  };
};