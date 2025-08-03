import { getAvailableSlots } from "./utils/db.js";

export const handler = async () => {
  const slots = await getAvailableSlots();
  return {
    statusCode: 200,
    body: JSON.stringify({ slots }),
  };
};
