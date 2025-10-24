using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Globalization;

namespace BACKENDPART2
{
    // Note: page markup uses Inherits="BACKENDPART2.Contact"
    public partial class Contact : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                EnsureSampleData();
                BindGrid();
            }
        }

        private void EnsureSampleData()
        {
            var list = Session["ClaimsList"] as List<Claim>;
            if (list == null)
            {
                list = new List<Claim>
                {
                    new Claim { ClaimId = "C1234", Type = "Lectures", Amount = 2300m, Date = new DateTime(2024,4,25), Status = "Pending" },
                    new Claim { ClaimId = "C1235", Type = "Tutors", Amount = 4500m, Date = new DateTime(2024,4,20), Status = "Approved" },
                    new Claim { ClaimId = "C1236", Type = "Managers", Amount = 1800m, Date = new DateTime(2024,4,18), Status = "Rejected" }
                };
                Session["ClaimsList"] = list;
            }
        }

        private void BindGrid()
        {
            var all = Session["ClaimsList"] as List<Claim> ?? new List<Claim>();
            string search = (SearchBox.Text ?? "").Trim().ToLower();
            string typeFilter = FilterType.SelectedValue ?? "";

            var filtered = all.Where(c =>
                (string.IsNullOrEmpty(typeFilter) || string.Equals(c.Type ?? "", typeFilter, StringComparison.OrdinalIgnoreCase)) &&
                (string.IsNullOrEmpty(search)
                    || (c.ClaimId ?? "").ToLower().Contains(search)
                    || (c.Type ?? "").ToLower().Contains(search)
                    || (c.Status ?? "").ToLower().Contains(search)
                    || c.Date.ToString("yyyy-MM-dd").Contains(search)
                    || c.Amount.ToString("N2", CultureInfo.InvariantCulture).Contains(search))
            ).OrderByDescending(c => c.Date).ToList();

            GridViewClaims.DataSource = filtered;
            GridViewClaims.DataBind();
        }

        protected void SearchButton_Click(object sender, EventArgs e)
        {
            BindGrid();
        }

        protected void RefreshTimer_Tick(object sender, EventArgs e)
        {
            // called by UpdatePanel Timer to refresh list
            BindGrid();
        }

        protected void GridViewClaims_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            GridViewClaims.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void GridViewClaims_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            // only show action buttons (approve/reject/save feedback) to coordinators
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            var role = (Session["UserRole"] as string) ?? "User";
            bool isCoordinator = string.Equals(role, "Coordinator", StringComparison.OrdinalIgnoreCase);

            var approveBtn = e.Row.FindControl("ApproveBtn") as LinkButton;
            var rejectBtn = e.Row.FindControl("RejectBtn") as LinkButton;
            var saveFb = e.Row.FindControl("SaveFeedbackBtn") as Button;

            if (approveBtn != null) approveBtn.Visible = isCoordinator;
            if (rejectBtn != null) rejectBtn.Visible = isCoordinator;
            if (saveFb != null) saveFb.Visible = isCoordinator;
        }

        protected void GridViewClaims_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string cmd = e.CommandName;
            string claimId = Convert.ToString(e.CommandArgument);

            var list = Session["ClaimsList"] as List<Claim>;
            if (list == null) return;

            var claim = list.FirstOrDefault(c => string.Equals(c.ClaimId, claimId, StringComparison.OrdinalIgnoreCase));
            if (claim == null) return;

            if (cmd == "Approve")
            {
                claim.Status = "Approved";
                Session["ClaimsList"] = list;
                BindGrid();
                StatusLabel.Text = $"Claim {claimId} approved.";
            }
            else if (cmd == "Reject")
            {
                claim.Status = "Rejected";
                Session["ClaimsList"] = list;
                BindGrid();
                StatusLabel.Text = $"Claim {claimId} rejected.";
            }
            else if (cmd == "SaveFeedback")
            {
                // find row and save feedback text
                foreach (GridViewRow row in GridViewClaims.Rows)
                {
                    var key = GridViewClaims.DataKeys[row.RowIndex]?.Value as string;
                    if (string.Equals(key, claimId, StringComparison.OrdinalIgnoreCase))
                    {
                        var tb = row.FindControl("FeedbackTextBox") as TextBox;
                        if (tb != null)
                        {
                            claim.Feedback = tb.Text?.Trim();
                            Session["ClaimsList"] = list;
                            BindGrid();
                            StatusLabel.Text = $"Feedback saved for {claimId}.";
                        }
                        break;
                    }
                }
            }
        }

        protected void ExportButton_Click(object sender, EventArgs e)
        {
            var all = Session["ClaimsList"] as List<Claim> ?? new List<Claim>();

            var sb = new StringBuilder();
            sb.AppendLine("ClaimId,Type,Amount,Date,Status,Feedback,Name,Surname,Email,ContractId,Phone");
            foreach (var c in all)
            {
                sb.AppendLine($"\"{EscapeCsv(c.ClaimId)}\",\"{EscapeCsv(c.Type)}\",\"{c.Amount}\",\"{c.Date:yyyy-MM-dd}\",\"{EscapeCsv(c.Status)}\",\"{EscapeCsv(c.Feedback)}\",\"{EscapeCsv(c.Name)}\",\"{EscapeCsv(c.Surname)}\",\"{EscapeCsv(c.SubmittedByEmail)}\",\"{EscapeCsv(c.ContractId)}\",\"{EscapeCsv(c.SubmittedPhone)}\"");
            }

            string fileName = $"claims_export_{DateTime.Now:yyyyMMddHHmmss}.csv";

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", $"attachment; filename={fileName}");
            Response.Write(sb.ToString());
            Response.Flush();
            HttpContext.Current.ApplicationInstance.CompleteRequest();
        }

        private static string EscapeCsv(string input)
        {
            if (input == null) return "";
            return input.Replace("\"", "\"\"").Replace("\r", " ").Replace("\n", " ");
        }
    }
}