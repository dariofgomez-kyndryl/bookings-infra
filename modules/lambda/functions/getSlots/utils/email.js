import { SESClient, SendEmailCommand } from "@aws-sdk/client-ses";

const ses = new SESClient();

export const sendConfirmationEmail = async ({ to, name, business, datetime, token }) => {
  const subject = `Your booking with ${business}`;
  const body = `
    <h3>Hello ${name},</h3>
    <p>Your booking has been confirmed for <strong>${datetime}</strong> at <strong>${business}</strong>.</p>
    <p>You can manage your booking using this link:</p>
    <p><a href="https://your-frontend-domain.com/manage-booking?token=${token}">Manage your booking</a></p>
  `;

  const command = new SendEmailCommand({
    Destination: {
      ToAddresses: [to],
    },
    Message: {
      Subject: {
        Data: subject,
      },
      Body: {
        Html: {
          Data: body,
        },
      },
    },
    Source: "noreply@yourdomain.com", // REEMPLAZAR
  });

  await ses.send(command);
};
