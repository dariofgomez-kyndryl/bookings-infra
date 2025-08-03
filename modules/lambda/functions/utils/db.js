import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import {
  DynamoDBDocumentClient,
  QueryCommand,
  GetCommand,
  PutCommand,
} from "@aws-sdk/lib-dynamodb";

const client = new DynamoDBClient();
export const ddb = DynamoDBDocumentClient.from(client);

export const getAvailableSlots = async () => {
  const params = {
    TableName: "Slots",
    KeyConditionExpression: "PK = :pk",
    ExpressionAttributeValues: {
      ":pk": "business#main", // fijo por ahora
    },
    FilterExpression: "#status = :available",
    ExpressionAttributeNames: {
      "#status": "status",
    },
  };
  const data = await ddb.send(new QueryCommand(params));
  return data.Items || [];
};

export const saveBooking = async (booking) => {
  const params = {
    TableName: "Bookings",
    Item: booking,
  };
  await ddb.send(new PutCommand(params));
};

export const getBookingById = async (id) => {
  const params = {
    TableName: "Bookings",
    Key: {
      PK: `booking#${id}`,
    },
  };
  const data = await ddb.send(new GetCommand(params));
  return data.Item;
};
