# Email Service Setup Guide

## Overview
This guide will help you set up the email service in your Spring Boot backend to send reports from the Flutter dashboard. The implementation uses your existing `SmsService.java` for email functionality.

## Files Created
1. `EmailController.java` - REST endpoints for email operations (uses existing SmsService)
2. `application.properties` - Email configuration (if not already configured)
3. `email-dependencies.xml` - Required Maven dependencies (if not already included)

## Setup Instructions

### 1. Add Dependencies to pom.xml (if not already present)
Add these dependencies to your `pom.xml` file if they're not already included:

```xml
<!-- Spring Boot Starter Mail -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-mail</artifactId>
</dependency>

<!-- Jakarta Mail API -->
<dependency>
    <groupId>jakarta.mail</groupId>
    <artifactId>jakarta.mail-api</artifactId>
</dependency>
```

### 2. Email Configuration (if not already configured)

#### Option A: Gmail Setup (Recommended)
1. **Enable 2-Factor Authentication** on your Gmail account
2. **Generate App Password**:
   - Go to Google Account Settings
   - Security → 2-Step Verification → App passwords
   - Generate a new app password for "Mail"
3. **Update application.properties** (if not already configured):
```properties
spring.mail.host=smtp.gmail.com
spring.mail.port=587
spring.mail.username=mossesjulius7@gmail.com
spring.mail.password=your-16-digit-app-password
spring.mail.properties.mail.smtp.auth=true
spring.mail.properties.mail.smtp.starttls.enable=true
spring.mail.properties.mail.smtp.starttls.required=true
```

**Note**: Your `SmsService.java` already has the sender email configured as `mossesjulius7@gmail.com`, so make sure this matches your Gmail configuration.

#### Option B: Other Email Providers
- **Outlook/Hotmail**: Use `smtp-mail.outlook.com` on port 587
- **Yahoo**: Use `smtp.mail.yahoo.com` on port 587
- **Custom SMTP**: Use your provider's SMTP settings

### 3. Add EmailController to Your Project

#### EmailController.java
Place this file in: `src/main/java/com/Prisons/Prison/controller/`

**Important**: This controller uses your existing `SmsService.java` for email functionality, so no additional service files are needed.

### 4. Test the Email Service

#### Test Endpoint
```bash
curl -X POST http://localhost:8080/api/v1/email/send-report \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "toEmail": "admin@example.com",
    "subject": "Test Report",
    "reportContent": "This is a test report content",
    "reportType": "dashboard_summary",
    "dateRange": {
      "start": "2024-01-01",
      "end": "2024-01-31"
    },
    "statistics": {
      "totalStaff": 10,
      "totalInmates": 50,
      "totalVisitors": 25
    }
  }'
```

## Available Endpoints

### 1. Send Report Email
- **URL**: `POST /api/v1/email/send-report`
- **Authorization**: Requires ADMIN role
- **Uses**: Your existing `SmsService.sendGeneralEmail()` method
- **Body**:
```json
{
  "toEmail": "admin@example.com",
  "subject": "Prison Visit Administration Report",
  "reportContent": "Full report text content...",
  "reportType": "dashboard_summary",
  "dateRange": {
    "start": "2024-01-01",
    "end": "2024-01-31"
  },
  "statistics": {
    "totalStaff": 10,
    "totalInmates": 50,
    "totalVisitors": 25
  }
}
```

### 2. Send Rejection Email
- **URL**: `POST /api/v1/email/send-rejection-email`
- **Authorization**: Requires ADMIN role
- **Uses**: Your existing `SmsService.sendGeneralEmail()` method
- **Body**:
```json
{
  "email": "visitor@example.com",
  "message": "Your visit request has been rejected."
}
```

### 3. Send General Email
- **URL**: `POST /api/v1/email/send-email`
- **Authorization**: Requires ADMIN role
- **Uses**: Your existing `SmsService.sendGeneralEmail()` method
- **Body**:
```json
{
  "email": "user@example.com",
  "message": "General notification message."
}
```

## Features

### Email Report Features
1. **Enhanced Message Format**: Professional report formatting with statistics summary
2. **Uses Existing Service**: Leverages your `SmsService.java` for email sending
3. **Consistent Sender**: Uses your configured sender email (`mossesjulius7@gmail.com`)
4. **Error Handling**: Comprehensive error handling and logging
5. **Security**: Admin-only access with JWT authentication

### Email Content Format
The report email includes:
- **Header**: Prison Visit Administration System branding
- **Summary**: Report type, date range, generation timestamp
- **Quick Statistics**: Staff, inmates, and visitors counts
- **Detailed Report**: Full report content from Flutter dashboard
- **Footer**: System information and contact details

## Integration with Existing SmsService

The `EmailController` integrates seamlessly with your existing `SmsService.java`:

- **No Code Changes**: Your `SmsService.java` remains unchanged
- **Reuses Configuration**: Uses your existing email sender configuration
- **Consistent Formatting**: Maintains your existing email formatting style
- **Same Error Handling**: Uses your existing error handling mechanisms

## Troubleshooting

### Common Issues

#### 1. Authentication Failed
```
Error: 535-5.7.8 Username and Password not accepted
```
**Solution**: 
- Use App Password instead of regular password
- Enable 2-Factor Authentication
- Check username format (full email address)
- Ensure `mossesjulius7@gmail.com` is properly configured

#### 2. Connection Timeout
```
Error: Connection timed out
```
**Solution**:
- Check firewall settings
- Verify SMTP host and port
- Try different port (465 for SSL, 587 for TLS)

#### 3. CORS Issues
```
Error: CORS policy blocked
```
**Solution**: Ensure your CORS configuration allows the email endpoints.

### Debug Mode
Enable email debug mode in `application.properties`:
```properties
spring.mail.properties.mail.debug=true
```

## Security Considerations

1. **App Passwords**: Use app-specific passwords, not regular passwords
2. **Environment Variables**: Store email credentials in environment variables
3. **Rate Limiting**: Consider implementing rate limiting for email endpoints
4. **Input Validation**: Validate email addresses and content length
5. **Logging**: Monitor email sending for security purposes

## Environment Variables (Recommended)
Instead of hardcoding credentials, use environment variables:

```properties
spring.mail.username=${EMAIL_USERNAME}
spring.mail.password=${EMAIL_PASSWORD}
```

Set these in your deployment environment or use a `.env` file (with proper security).

## Integration with Flutter Frontend
The Flutter dashboard is already configured to use these endpoints:
- Report generation: `/api/v1/email/send-report`
- Rejection emails: `/api/v1/email/send-rejection-email`
- General notifications: `/api/v1/email/send-email`

No additional frontend changes are needed.

## Benefits of Using Existing SmsService

1. **No Duplication**: Reuses existing email infrastructure
2. **Consistent Configuration**: Uses your existing email settings
3. **Maintained Code**: No changes to your existing service
4. **Unified Logging**: All emails go through the same service
5. **Easier Maintenance**: Single point of email configuration 