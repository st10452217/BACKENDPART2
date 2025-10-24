using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace BACKENDPART2
{
    public partial class Co_ordinator_Dashboard : Page
    {
        // declare server controls expected by markup
        protected Label RoleLabel;
        protected Button SetCoordinatorBtn;
        protected Label LblTotal;
        protected GridView GridViewCoordinator;
        protected Label CoordinatorStatus;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                EnsureSampleData();
                BindClaims();
            }

            // show role
            if (RoleLabel != null)
                RoleLabel.Text = "Session role: " + ((Session["UserRole"] as string) ?? "User");
        }

        // create sample data if none (session-backed)
        private void EnsureSampleData()
        {
            var list = Session["ClaimsList"] as List<Claim>;
            if (list == null)
            {
                list = new List<Claim>
                {
                    new Claim { ClaimId = "CL1001", Type="Lectures", Name="Lindokuhle", Surname="M", Amount = 1200m, Date = DateTime.UtcNow.AddDays(-4), Status = "Pending" },
                    new Claim { ClaimId = "CL1002", Type="Tutors", Name="Alicia", Surname="P", Amount = 560m, Date = DateTime.UtcNow.AddDays(-8), Status = "Approved", Feedback = "Approved - payment pending" },
                    new Claim { ClaimId = "CL1003", Type="Managers", Name="Thabo", Surname="N", Amount = 980m, Date = DateTime.UtcNow.AddDays(-2), Status = "Rejected", Feedback = "Missing register" }
                };
                Session["ClaimsList"] = list;
            }
        }

        private void BindClaims()
        {
            var list = Session["ClaimsList"] as List<Claim> ?? new List<Claim>();
            if (LblTotal != null) LblTotal.Text = list.Count.ToString();

            if (GridViewCoordinator != null)
            {
                GridViewCoordinator.DataSource = list.OrderByDescending(c => c.Date).ToList();
                GridViewCoordinator.DataBind();
            }
        }

        protected void SetCoordinatorBtn_Click(object sender, EventArgs e)
        {
            Session["UserRole"] = "Coordinator";
            if (RoleLabel != null) RoleLabel.Text = "Session role: Coordinator";
            BindClaims();
        }

        protected void GridViewCoordinator_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            if (GridViewCoordinator == null) return;
            GridViewCoordinator.PageIndex = e.NewPageIndex;
            BindClaims();
        }

        // show approve/reject to everyone here (coordinator should use these)
        protected void GridViewCoordinator_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            // ensure status badge CSS class is present (markup already sets class)
            if (e.Row.RowType != DataControlRowType.DataRow) return;
            // nothing else needed; actions are visible by markup
        }

        protected void GridViewCoordinator_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string cmd = e.CommandName;
            string claimId = Convert.ToString(e.CommandArgument);
            var list = Session["ClaimsList"] as List<Claim>;
            if (list == null) return;
            var claim = list.FirstOrDefault(c => string.Equals(c.ClaimId, claimId, StringComparison.OrdinalIgnoreCase));
            if (claim == null) return;

            if (string.Equals(cmd, "Approve", StringComparison.OrdinalIgnoreCase))
            {
                claim.Status = "Approved";
                claim.Feedback = claim.Feedback ?? "Approved by coordinator";
                if (CoordinatorStatus != null) CoordinatorStatus.Text = $"Claim {claimId} approved.";
            }
            else if (string.Equals(cmd, "Reject", StringComparison.OrdinalIgnoreCase))
            {
                claim.Status = "Rejected";
                claim.Feedback = claim.Feedback ?? "Rejected by coordinator";
                if (CoordinatorStatus != null) CoordinatorStatus.Text = $"Claim {claimId} rejected.";
            }

            // persist and refresh
            Session["ClaimsList"] = list;
            BindClaims();
        }
    }
}