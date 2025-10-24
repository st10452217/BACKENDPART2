using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Globalization;
using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient; // Required for SQL Server connection

namespace BACKENDPART2
{
    public partial class About : Page
    {
        // 🚨 Connection String using Microsoft.Data.SqlClient
        private const string ConnectionString = "Data Source=LabVM1846780\\SQLEXPRESS;Initial Catalog=SMARTCLAIMER;Integrated Security=True;Encrypt=True;Trust Server Certificate=True;";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Restore previously saved values from Session (optional for user experience)
                if (Session["ClaimIssue"] != null) TextBox1.Text = Session["ClaimIssue"].ToString();
                if (Session["ClaimType"] != null) DropDownList1.SelectedValue = Session["ClaimType"].ToString();
                if (Session["HourlyRate"] != null) HourlyRateTextBox.Text = Session["HourlyRate"].ToString();
                if (Session["Email"] != null) EmailTextBox.Text = Session["Email"].ToString();
                if (Session["Phone"] != null) PhoneTextBox.Text = Session["Phone"].ToString();
                if (Session["Name"] != null) NameTextBox.Text = Session["Name"].ToString();
                if (Session["Surname"] != null) SurnameTextBox.Text = Session["Surname"].ToString();
                if (Session["Address"] != null) AddressTextBox.Text = Session["Address"].ToString();
                if (Session["ContractId"] != null) ContractTextBox.Text = Session["ContractId"].ToString();
                if (Session["StartDate"] is DateTime sd) StartDateTextBox.Text = sd.ToString("yyyy-MM-dd");
                if (Session["EndDate"] is DateTime ed) EndDateTextBox.Text = ed.ToString("yyyy-MM-dd");
                if (Session["DaysPerWeek"] is int dpw) DaysPerWeekTextBox.Text = dpw.ToString(CultureInfo.InvariantCulture);
                if (Session["HoursPerDay"] is decimal hpd) HoursPerDayTextBox.Text = hpd.ToString(CultureInfo.InvariantCulture);
            }
        }

        protected void SubmitButton_Click(object sender, EventArgs e)
        {
            // --- 1. Validation and Data Collection ---
            if (!Page.IsValid)
            {
                SetStatus("Please fix validation errors.", true);
                return;
            }

            var email = EmailTextBox.Text?.Trim() ?? string.Empty;
            var phone = PhoneTextBox.Text?.Trim() ?? string.Empty;

            // Server-side regex validation (reinforcing client validation)
            if (!Regex.IsMatch(email, @"^[^\s@]+@[^\s@]+\.[^\s@]+$")) { SetStatus("Invalid email format.", true); return; }
            if (!Regex.IsMatch(phone, @"^\+?\d{7,15}$")) { SetStatus("Invalid phone format. Use digits, optional +, 7–15 digits.", true); return; }

            string claimIssue = TextBox1.Text?.Trim() ?? string.Empty;
            string claimType = DropDownList1.SelectedValue ?? string.Empty;

            if (string.IsNullOrEmpty(claimIssue) || claimIssue.Length < 10) { SetStatus("Provide a detailed issue description.", true); return; }
            if (string.IsNullOrEmpty(claimType)) { SetStatus("Please select a claim type.", true); return; }

            // Numeric/Date parsing with validation
            if (!decimal.TryParse(HourlyRateTextBox.Text?.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out decimal hourlyRate) || hourlyRate < 0m) { SetStatus("Provide a valid hourly rate (number).", true); return; }
            if (!int.TryParse(DaysPerWeekTextBox.Text?.Trim(), out int daysPerWeek) || daysPerWeek <= 0 || daysPerWeek > 7) { SetStatus("Provide valid days per week (1-7).", true); return; }
            if (!decimal.TryParse(HoursPerDayTextBox.Text?.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out decimal hoursPerDay) || hoursPerDay <= 0m) { SetStatus("Provide valid hours per day (number).", true); return; }
            if (!DateTime.TryParse(StartDateTextBox.Text?.Trim(), out DateTime startDate)) { SetStatus("Provide a valid start date.", true); return; }
            if (!DateTime.TryParse(EndDateTextBox.Text?.Trim(), out DateTime endDate)) { SetStatus("Provide a valid end date.", true); return; }
            if (endDate < startDate) { SetStatus("End date must be the same as or after start date.", true); return; }

            // Claimant Details
            string name = NameTextBox.Text?.Trim() ?? string.Empty;
            string surname = SurnameTextBox.Text?.Trim() ?? string.Empty;
            string address = AddressTextBox.Text?.Trim() ?? string.Empty;
            string contractId = ContractTextBox.Text?.Trim() ?? string.Empty;

            // Calculation (For display/summary purposes)
            double totalDays = (endDate - startDate).TotalDays + 1;
            int wholeWeeks = (int)(totalDays / 7);
            int remainderDays = (int)(totalDays % 7);
            int totalWorkedDays = wholeWeeks * daysPerWeek + Math.Min(remainderDays, daysPerWeek);
            if (totalWorkedDays > totalDays) totalWorkedDays = (int)totalDays;
            decimal totalHours = totalWorkedDays * hoursPerDay;
            decimal totalAmount = Math.Round(totalHours * hourlyRate, 2);

            // --- 2. File Upload ---
            string uploadsFolder = Server.MapPath("~/App_Data/Uploads");
            Directory.CreateDirectory(uploadsFolder);
            string registerPath = SaveUploadedFile(RegisterUpload, uploadsFolder, "_reg_");
            string otherPath = SaveUploadedFile(FileUpload1, uploadsFolder, "_doc_");

            if (registerPath == "Error" || otherPath == "Error")
            {
                // Status message is set inside SaveUploadedFile
                return;
            }

            // --- 3. Save to Database ---
            int newClaimId;
            try
            {
                newClaimId = SaveClaimToDatabase(
                    claimIssue, claimType, hourlyRate, startDate, endDate, daysPerWeek, hoursPerDay,
                    name, surname, email, phone, address, contractId,
                    registerPath, otherPath
                );
            }
            catch (Exception ex)
            {
                SetStatus($"Database error: {ex.Message}. Check ConnectionString and SQL permissions.", true);
                return;
            }

            // --- 4. Update UI/Session ---
            Session["ClaimID"] = newClaimId;
            SetStatus($"Claim submitted successfully! Claim ID: {newClaimId}", false);

            // Render a summary (using standard C# String.Format)
            var sb = new StringBuilder();
            sb.AppendLine("<div style='margin-top:16px;padding:12px;border:1px solid #e3e3e3;border-radius:6px;background:#fff;'>");
            sb.AppendLine("<h4>Submitted Claim Report</h4>");
            sb.AppendLine(string.Format("<p><strong>Claim ID:</strong> {0}</p>", newClaimId));
            sb.AppendLine(string.Format("<p><strong>Issue:</strong><br/>{0}</p>", HttpUtility.HtmlEncode(claimIssue).Replace("\n", "<br/>")));
            sb.AppendLine(string.Format("<p><strong>Type:</strong> {0}</p>", HttpUtility.HtmlEncode(claimType)));
            sb.AppendLine(string.Format("<p><strong>Email:</strong> {0}</p>", HttpUtility.HtmlEncode(email)));
            sb.AppendLine(string.Format("<p><strong>Period:</strong> {0:yyyy-MM-dd} to {1:yyyy-MM-dd}</p>", startDate, endDate));
            sb.AppendLine(string.Format("<p><strong>Total amount (ZAR):</strong> <strong>R{0:N2}</strong></p>", totalAmount));
            sb.AppendLine("</div>");
            SubmittedSummary.Text = sb.ToString();
        }

        /// <summary>
        /// Inserts claim data into the SQL Server Claims table using parameterized query.
        /// </summary>
        /// <returns>The newly generated ClaimID (identity value).</returns>
        private int SaveClaimToDatabase(
            string issueDetails, string claimType, decimal hourlyRate, DateTime startDate, DateTime endDate,
            int daysPerWeek, decimal hoursPerDay, string name, string surname, string email, string phone,
            string address, string contractId, string registerPath, string otherPath)
        {
            // SQL query to insert data and retrieve the IDENTITY value
            string sql = @"
                INSERT INTO Claims (
                    IssueDetails, ClaimType, HourlyRate, StartDate, EndDate, DaysPerWeek, HoursPerDay,
                    Name, Surname, Email, Phone, Address, ContractID,
                    StudentRegisterFileName, OtherDocumentsFileName
                ) 
                OUTPUT INSERTED.ClaimID
                VALUES (
                    @IssueDetails, @ClaimType, @HourlyRate, @StartDate, @EndDate, @DaysPerWeek, @HoursPerDay,
                    @Name, @Surname, @Email, @Phone, @Address, @ContractID,
                    @StudentRegisterFileName, @OtherDocumentsFileName
                )";

            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn))
            {
                // Use parameters to prevent SQL Injection
                cmd.Parameters.AddWithValue("@IssueDetails", issueDetails);
                cmd.Parameters.AddWithValue("@ClaimType", claimType);
                cmd.Parameters.AddWithValue("@HourlyRate", hourlyRate);
                cmd.Parameters.AddWithValue("@StartDate", startDate.Date);
                cmd.Parameters.AddWithValue("@EndDate", endDate.Date);
                cmd.Parameters.AddWithValue("@DaysPerWeek", daysPerWeek);
                cmd.Parameters.AddWithValue("@HoursPerDay", hoursPerDay);
                // Use DBNull.Value for optional fields that are empty strings
                cmd.Parameters.AddWithValue("@Name", (object)name ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Surname", (object)surname ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Email", email);
                cmd.Parameters.AddWithValue("@Phone", (object)phone ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Address", (object)address ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@ContractID", (object)contractId ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@StudentRegisterFileName", (object)registerPath ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@OtherDocumentsFileName", (object)otherPath ?? DBNull.Value);

                conn.Open();

                // ExecuteScalar retrieves the ClaimID returned by the OUTPUT clause
                object result = cmd.ExecuteScalar();

                if (result != null && int.TryParse(result.ToString(), out int claimId))
                {
                    return claimId;
                }

                throw new Exception("Claim submission failed to return a new ID after insertion.");
            }
        }

        /// <summary>
        /// Saves an uploaded file to the specified folder with a unique name.
        /// </summary>
        /// <returns>The full server path of the saved file, or null if no file was uploaded, or "Error" on failure.</returns>
        private string SaveUploadedFile(System.Web.UI.WebControls.FileUpload fileUploadControl, string uploadsFolder, string prefix)
        {
            if (fileUploadControl.HasFile)
            {
                try
                {
                    string safeFileName = Path.GetFileName(fileUploadControl.FileName);
                    string uniqueName = Guid.NewGuid().ToString("N") + prefix + safeFileName;
                    string savePath = Path.Combine(uploadsFolder, uniqueName);
                    fileUploadControl.SaveAs(savePath);
                    return savePath; // Return the full server path
                }
                catch (Exception ex)
                {
                    // In a real app, you'd log the exception here
                    SetStatus($"File upload failed for {fileUploadControl.ID}: {ex.Message}", true);
                    return "Error";
                }
            }
            return null;
        }


        protected void ExportReport_Click(object sender, EventArgs e)
        {
            // Placeholder for future database query/export logic
            SetStatus("Export functionality would query the database to generate a report.", false);
        }

        private void SetStatus(string message, bool isError)
        {
            // Helper method for consistent status updates
            StatusLabel.ForeColor = isError ? System.Drawing.Color.Red : System.Drawing.Color.Green;
            StatusLabel.Text = message;
        }
    }
}