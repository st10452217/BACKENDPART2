<%@ Page Title="CLAIM SMARTER" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs" Inherits="BACKENDPART2.About" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="claim-container" aria-labelledby="pageTitle">
        <h1 id="pageTitle" class="claim-title">Submit Claim</h1>

        <div class="claim-card">
            <section class="claim-form" aria-labelledby="formTitle">
                <h2 id="formTitle" class="section-heading">Describe your issue</h2>

                <div class="form-row">
                    <label for="<%= TextBox1.ClientID %>">Issue details</label>
                    <asp:TextBox ID="TextBox1" runat="server" TextMode="MultiLine" Rows="6" CssClass="form-control textarea" placeholder="Explain your claim issue (what happened, when, reference numbers)..."></asp:TextBox>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="<%= DropDownList1.ClientID %>">Claim Type</label>
                        <asp:DropDownList ID="DropDownList1" AccessKey="C" runat="server" CssClass="form-control">
                            <asp:ListItem Text="Select Type" Value="" Selected="True" />
                            <asp:ListItem Text="Lectures" Value="Lectures" />
                            <asp:ListItem Text="Tutors" Value="Tutors" />
                            <asp:ListItem Text="Managers" Value="Managers" />
                        </asp:DropDownList>
                    </div>

                    <div class="form-group">
                        <label for="<%= HourlyRateTextBox.ClientID %>">Hourly Rate (ZAR)</label>
                        <asp:TextBox ID="HourlyRateTextBox" runat="server" CssClass="form-control" placeholder="150.00"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label for="<%= EmailTextBox.ClientID %>">Email</label>
                        <asp:TextBox ID="EmailTextBox" runat="server" CssClass="form-control" placeholder="name@institution.edu" Width="100%"></asp:TextBox>
                        <asp:RegularExpressionValidator ID="EmailValidator" runat="server" ControlToValidate="EmailTextBox"
                            ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$" ErrorMessage="Enter a valid email address." ForeColor="Red" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label for="<%= PhoneTextBox.ClientID %>">Phone</label>
                        <asp:TextBox ID="PhoneTextBox" runat="server" CssClass="form-control" placeholder="+27123456789"></asp:TextBox>
                        <asp:RegularExpressionValidator ID="PhoneValidator" runat="server" ControlToValidate="PhoneTextBox"
                            ValidationExpression="^\+?\d{7,15}$" ErrorMessage="Phone must be digits, optional leading +, 7–15 digits." ForeColor="Red" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label for="<%= StartDateTextBox.ClientID %>">Start Date</label>
                        <asp:TextBox ID="StartDateTextBox" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label for="<%= EndDateTextBox.ClientID %>">End Date</label>
                        <asp:TextBox ID="EndDateTextBox" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label for="<%= DaysPerWeekTextBox.ClientID %>">Days / week</label>
                        <asp:TextBox ID="DaysPerWeekTextBox" runat="server" CssClass="form-control" placeholder="e.g. 5"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label for="<%= HoursPerDayTextBox.ClientID %>">Hours / day</label>
                        <asp:TextBox ID="HoursPerDayTextBox" runat="server" CssClass="form-control" placeholder="e.g. 8"></asp:TextBox>
                    </div>
                </div>

                <h3 class="section-heading">Your details</h3>
                <div class="form-grid">
                    <div class="form-group">
                        <label for="<%= NameTextBox.ClientID %>">Name</label>
                        <asp:TextBox ID="NameTextBox" runat="server" CssClass="form-control" placeholder="First name"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="<%= SurnameTextBox.ClientID %>">Surname</label>
                        <asp:TextBox ID="SurnameTextBox" runat="server" CssClass="form-control" placeholder="Surname"></asp:TextBox>
                    </div>
                    <div class="form-group full">
                        <label for="<%= AddressTextBox.ClientID %>">Address</label>
                        <asp:TextBox ID="AddressTextBox" runat="server" CssClass="form-control" placeholder="Enter your address" Width="100%"></asp:TextBox>
                    </div>
                    <div class="form-group">
                        <label for="<%= ContractTextBox.ClientID %>">Contract ID</label>
                        <asp:TextBox ID="ContractTextBox" runat="server" CssClass="form-control" placeholder="Contract ID"></asp:TextBox>
                    </div>
                </div>

                <h3 class="section-heading">Attachments</h3>
                <div class="form-grid-1">
                    <div class="form-group">
                        <label for="<%= RegisterUpload.ClientID %>">Student register</label><br />
                        <asp:FileUpload ID="RegisterUpload" runat="server" CssClass="form-control-file" />
                    </div>
                    <div class="form-group">
                        <label for="<%= FileUpload1.ClientID %>">Other documents</label><br />
                        <asp:FileUpload ID="FileUpload1" runat="server" CssClass="form-control-file" />
                    </div>
                </div>

                <div class="form-actions">
                    <asp:Button ID="SubmitButton" runat="server" Text="Submit Claim" CssClass="btn btn-primary btn-submit" OnClick="SubmitButton_Click" />
                    <asp:Button ID="ExportButton" runat="server" Text="Export Report (CSV)" CssClass="btn btn-outline" OnClick="ExportReport_Click" />
                    <asp:Label ID="StatusLabel" runat="server" ForeColor="Green" CssClass="status-label" />
                </div>
            </section>

            <aside class="claim-summary" aria-labelledby="summaryTitle">
                <h2 id="summaryTitle" class="section-heading">Submission Summary</h2>
                <div class="summary-box">
                    <p class="muted">After submitting, a detailed report and calculated total will appear here.</p>
                    <asp:Literal ID="SubmittedSummary" runat="server" />
                    <div class="help">
                        <h4>Tips</h4>
                        <ul>
                            <li>Provide clear dates and hours — system will calculate total owed.</li>
                            <li>Attach student registers to speed approval.</li>
                            <li>Use a professional email for notifications.</li>
                        </ul>
                    </div>
                </div>
            </aside>
        </div>
    </main>

    <style>
        /* High-level intuitive design for Submit Claim page */
        .claim-container { max-width:1100px; margin:20px auto; padding:16px; font-family: "Segoe UI", Roboto, Arial, sans-serif; }
        .claim-title { text-align:center; background:#234a8f; color:#fff; padding:18px; border-radius:8px; font-size:28px; margin-bottom:18px; box-shadow:0 6px 18px rgba(35,74,143,0.08); }
        .claim-card { display:grid; grid-template-columns: 1fr 360px; gap:22px; align-items:start; }
        .claim-form { background:#fff; padding:18px; border-radius:10px; box-shadow:0 8px 24px rgba(15,35,70,0.06); border:1px solid #e8eef6; }
        .claim-summary { background:#f8fbff; padding:18px; border-radius:10px; border:1px solid #e6f0ff; box-shadow:none; }
        .section-heading { margin:0 0 10px 0; color:#1b4f9c; font-size:16px; }
        .form-row { margin-bottom:12px; }
        .form-grid { display:grid; grid-template-columns: repeat(2, 1fr); gap:12px; margin-bottom:12px; }
        .form-grid-1 { display:flex; gap:12px; margin-bottom:12px; flex-wrap:wrap; }
        .form-group { display:flex; flex-direction:column; }
        .form-group.full { grid-column:1 / -1; }
        label { font-weight:600; font-size:13px; color:#223; margin-bottom:6px; }
        .form-control, .form-control-file { padding:8px 10px; border-radius:6px; border:1px solid #e6eef6; background:#fbfdff; }
        .textarea { min-height:120px; resize:vertical; }
        .form-actions { margin-top:10px; display:flex; gap:10px; align-items:center; }
        .btn { padding:10px 14px; border-radius:8px; cursor:pointer; font-weight:600; border:1px solid transparent; }
        .btn-primary { background:#1b4f9c; color:#fff; border-color:#163f6d; }
        .btn-outline { background:#fff; color:#1b4f9c; border-color:#d7e3f6; }
        .btn-submit { box-shadow:0 6px 16px rgba(27,79,156,0.12); }
        .status-label { margin-left:8px; font-weight:600; }
        .summary-box .muted { color:#6b7280; font-size:13px; margin-bottom:10px; }
        .help { margin-top:12px; font-size:13px; color:#334155; }
        .help ul { padding-left:18px; margin:6px 0; }

        @media (max-width: 980px) {
            .claim-card { grid-template-columns: 1fr; }
            .claim-summary { order: 2; }
        }
    </style>
</asp:Content>