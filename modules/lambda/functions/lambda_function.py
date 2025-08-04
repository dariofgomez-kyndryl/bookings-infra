import json
import os
import uuid
import boto3
from datetime import datetime, timedelta

ses_client = boto3.client('ses')

def lambda_handler(event, context):
    print(f"Received event: {json.dumps(event)}") # Mantenemos esta línea para depuración

    try:
        # ¡IMPORTANTE CAMBIO AQUÍ!
        # Directamente usa 'event' como el cuerpo de la solicitud, ya que API Gateway lo pasa así ahora.
        # Quitamos la validación 'if 'body' not in event' y el 'json.loads(event['body'])'
        body = event 
        
        # Validar campos requeridos directamente del 'body' (que ahora es el 'event')
        required_fields = ['username', 'email', 'service', 'date', 'time', 'servicePrice', 'serviceDuration', 'status']
        for field in required_fields:
            if field not in body or not body[field]:
                return {
                    'statusCode': 400,
                    'headers': { 'Content-Type': 'application/json' },
                    'body': json.dumps({ 'message': f'Missing or empty field: {field}' })
                }
        
        username = body['username']
        email = body['email']
        service = body['service']
        service_price = body['servicePrice']
        service_duration = body['serviceDuration']
        booking_date_str = body['date']
        booking_time_str = body['time']
        status = body['status']
        
        booking_id = str(uuid.uuid4())
        
        try:
            booking_datetime = datetime.strptime(f"{booking_date_str} {booking_time_str}", "%Y-%m-%d %H:%M")
        except ValueError:
            return {
                'statusCode': 400,
                'headers': { 'Content-Type': 'application/json' },
                'body': json.dumps({ 'message': 'Invalid date or time format. Expected YYYY-MM-DD and HH:MM.' })
            }
        
        if booking_datetime < datetime.now():
            return {
                'statusCode': 400,
                'headers': { 'Content-Type': 'application/json' },
                'body': json.dumps({ 'message': 'Cannot book an appointment in the past.' })
            }

        table_name = os.environ.get('DYNAMODB_TABLE_NAME')
        if not table_name:
            raise ValueError("DYNAMODB_TABLE_NAME environment variable not set.")
            
        dynamodb = boto3.resource('dynamodb')
        table = dynamodb.Table(table_name)
        
        item = {
            'bookingId': booking_id,
            'username': username,
            'email': email,
            'service': service,
            'servicePrice': service_price,
            'serviceDuration': service_duration,
            'bookingDate': booking_date_str,
            'bookingTime': booking_time_str,
            'timestamp': int(booking_datetime.timestamp()),
            'createdAt': datetime.now().isoformat(),
            'status': status
        }
        
        table.put_item(Item=item)
        
        try:
            send_confirmation_email(email, username, service, service_price, booking_date_str, booking_time_str, booking_id)
        except Exception as email_error:
            print(f"Error sending email: {email_error}")

        return {
            'statusCode': 200,
            'headers': { 'Content-Type': 'application/json' },
            'body': json.dumps({ 
                'message': 'Booking created successfully', 
                'bookingId': booking_id 
            })
        }
        
    except ValueError as ve:
        return {
            'statusCode': 500,
            'headers': { 'Content-Type': 'application/json' },
            'body': json.dumps({ 'message': str(ve) })
        }
    except Exception as e:
        print(f"Error: {e}")
        return {
            'statusCode': 500,
            'headers': { 'Content-Type': 'application/json' },
            'body': json.dumps({ 'message': 'Failed to create booking due to internal error' })
        }

def send_confirmation_email(recipient_email, username, service, service_price, date, time, booking_id):
    sender_email = os.environ.get('SENDER_EMAIL')
    if not sender_email:
        raise ValueError("SENDER_EMAIL environment variable not set for email sending.")

    subject = "¡Tu cita en Elite Barbershop ha sido confirmada!"
    
    try:
        date_obj = datetime.strptime(date, "%Y-%m-%d")
        # Ajusta el idioma si lo necesitas, por defecto será en inglés o el del sistema
        formatted_date = date_obj.strftime("%A, %d de %B de %Y") 
    except ValueError:
        formatted_date = date

    body_html = f"""
    <html>
    <head></head>
    <body>
      <p>Hola <strong>{username}</strong>,</p>
      <p>¡Gracias por reservar en Elite Barbershop!</p>
      <p>Tu cita ha sido confirmada con los siguientes detalles:</p>
      <ul>
        <li><strong>Servicio:</strong> {service}</li>
        <li><strong>Precio:</strong> ${service_price}</li>
        <li><strong>Fecha:</strong> {formatted_date}</li>
        <li><strong>Hora:</strong> {time}</li>
        <li><strong>ID de Reserva:</strong> {booking_id}</li>
      </ul>
      <p>Te esperamos en Elite Barbershop. Por favor, llega unos minutos antes de tu cita.</p>
      <p>Si necesitas modificar o cancelar tu reserva, por favor contáctanos.</p>
      <p>Atentamente,</p>
      <p>El equipo de Elite Barbershop</p>
    </body>
    </html>
    """
    
    try:
        response = ses_client.send_email(
            Source=sender_email,
            Destination={
                'ToAddresses': [
                    recipient_email,
                ],
            },
            Message={
                'Subject': {
                    'Charset': 'UTF-8',
                    'Data': subject,
                },
                'Body': {
                    'Html': {
                        'Charset': 'UTF-8',
                        'Data': body_html,
                    },
                },
            }
        )
        print(f"Email sent successfully! MessageId: {response['MessageId']}")
    except Exception as e:
        print(f"Error sending email: {e}")
        raise