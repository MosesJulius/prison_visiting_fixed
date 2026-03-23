package com.Prisons.Prison.controller;

import com.Prisons.Prison.service.SmsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/email")
@CrossOrigin
public class EmailController {

    @Autowired
    private SmsService smsService;

    @PostMapping("/send-report")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> sendReport(@RequestBody Map<String, Object> request) {
        try {
            String toEmail = (String) request.get("toEmail");
            String subject = (String) request.get("subject");
            String reportContent = (String) request.get("reportContent");
            String reportType = (String) request.get("reportType");
            
            @SuppressWarnings("unchecked")
            Map<String, Object> dateRange = (Map<String, Object>) request.get("dateRange");
            @SuppressWarnings("unchecked")
            Map<String, Object> statistics = (Map<String, Object>) request.get("statistics");

            if (toEmail == null || subject == null || reportContent == null) {
                return ResponseEntity.badRequest()
                    .body(Map.of(
                        "success", false,
                        "message", "Missing required fields: toEmail, subject, or reportContent"
                    ));
            }

            // Create enhanced email message with report content
            String enhancedMessage = createReportEmailMessage(reportContent, reportType, dateRange, statistics);
            
            // Use existing SmsService to send the email
            smsService.sendGeneralEmail(toEmail, subject, enhancedMessage);

            return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Report sent successfully to " + toEmail
            ));

        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                .body(Map.of(
                    "success", false,
                    "message", "Error sending report: " + e.getMessage()
                ));
        }
    }

    @PostMapping("/send-rejection-email")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> sendRejectionEmail(@RequestBody Map<String, Object> request) {
        try {
            String toEmail = (String) request.get("email");
            String message = (String) request.get("message");

            if (toEmail == null || message == null) {
                return ResponseEntity.badRequest()
                    .body(Map.of(
                        "success", false,
                        "message", "Missing required fields: email or message"
                    ));
            }

            // Use existing SmsService to send rejection email
            smsService.sendGeneralEmail(toEmail, "Visit Request Rejected", message);

            return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Rejection email sent successfully"
            ));

        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                .body(Map.of(
                    "success", false,
                    "message", "Error sending rejection email: " + e.getMessage()
                ));
        }
    }

    @PostMapping("/send-email")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> sendEmail(@RequestBody Map<String, Object> request) {
        try {
            String toEmail = (String) request.get("email");
            String message = (String) request.get("message");

            if (toEmail == null || message == null) {
                return ResponseEntity.badRequest()
                    .body(Map.of(
                        "success", false,
                        "message", "Missing required fields: email or message"
                    ));
            }

            // Use existing SmsService to send general email
            smsService.sendGeneralEmail(toEmail, "Prison Visit System Notification", message);

            return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Email sent successfully"
            ));

        } catch (Exception e) {
            return ResponseEntity.internalServerError()
                .body(Map.of(
                    "success", false,
                    "message", "Error sending email: " + e.getMessage()
                ));
        }
    }

    /**
     * Create an enhanced email message that includes the report content
     */
    private String createReportEmailMessage(String reportContent, String reportType, 
                                          Map<String, Object> dateRange, Map<String, Object> statistics) {
        String startDate = (String) dateRange.get("start");
        String endDate = (String) dateRange.get("end");
        
        int totalStaff = (Integer) statistics.get("totalStaff");
        int totalInmates = (Integer) statistics.get("totalInmates");
        int totalVisitors = (Integer) statistics.get("totalVisitors");
        
        String generatedDate = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));

        return String.format("""
            PRISON VISIT ADMINISTRATION SYSTEM
            ===================================
            
            REPORT SUMMARY
            --------------
            Report Type: %s
            Date Range: %s to %s
            Generated On: %s
            
            QUICK STATISTICS:
            • Total Staff Members: %d
            • Total Inmates: %d
            • Total Approved Visitors: %d
            
            DETAILED REPORT:
            ================
            
            %s
            
            ---
            This report was automatically generated by the Prison Visit Administration System.
            For questions or concerns, please contact the prison administration.
            """, 
            reportType, startDate, endDate, generatedDate, 
            totalStaff, totalInmates, totalVisitors, 
            reportContent
        );
    }
} 