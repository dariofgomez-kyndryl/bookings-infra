import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, ScanCommand } from "@aws-sdk/lib-dynamodb";

const client = DynamoDBDocumentClient.from(new DynamoDBClient());

export async function getAvailableSlots() {
  const params = {
    TableName: "Slots",
    FilterExpression: "available = :available",
    ExpressionAttributeValues: {
      ":available": true
    }
  };

  const result = await client.send(new ScanCommand(params));
  return result.Items || [];
}
