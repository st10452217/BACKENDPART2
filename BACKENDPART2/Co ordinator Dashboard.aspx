<%@ Page Title="Coordinator Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Co ordinator Dashboard.aspx.cs" Inherits="BACKENDPART2.Co_ordinator_Dashboard" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="dashboard-container">
        <header class="dashboard-header">
            <div>
                <h1 class="dashboard-title">Coordinator Dashboard</h1>
                <p class="dashboard-sub">Review, approve or reject submitted claims — color indicates status.</p>
            </div>
            <div class="dashboard-actions">
                <asp:Label ID="RoleLabel" runat="server" CssClass="role-label" />
                <asp:Button ID="SetCoordinatorBtn" runat="server" Text="Set role = Coordinator (test)" OnClick="SetCoordinatorBtn_Click" CssClass="mini-btn" />
            </div>
        </header>

        <section class="metrics-row" aria-hidden="false">
            <div class="metric">
                <div class="metric-title">Total claims</div>
                <div class="metric-value"><asp:Label ID="LblTotal" runat="server" Font-Bold="true" Text="0" /></div>
            </div>

            <div class="metric pending">
                <div class="metric-title">Pending</div>
                <div class="metric-value">
                    <%= (Session["ClaimsList"] as System.Collections.Generic.List<BACKENDPART2.Claim>)?.Count(c => (c.Status ?? "").Equals("Pending", StringComparison.OrdinalIgnoreCase)) ?? 0 %>
                </div>
            </div>

            <div class="metric approved">
                <div class="metric-title">Approved</div>
                <div class="metric-value">
                    <%= (Session["ClaimsList"] as System.Collections.Generic.List<BACKENDPART2.Claim>)?.Count(c => (c.Status ?? "").Equals("Approved", StringComparison.OrdinalIgnoreCase)) ?? 0 %>
                </div>
            </div>

            <div class="metric rejected">
                <div class="metric-title">Rejected</div>
                <div class="metric-value">
                    <%= (Session["ClaimsList"] as System.Collections.Generic.List<BACKENDPART2.Claim>)?.Count(c => (c.Status ?? "").Equals("Rejected", StringComparison.OrdinalIgnoreCase)) ?? 0 %>
                </div>
            </div>
        </section>

        <section class="grid-card">
            <asp:GridView ID="GridViewCoordinator" runat="server" AutoGenerateColumns="false" DataKeyNames="ClaimId" CssClass="claim-table"
                AllowPaging="true" PageSize="12"
                OnPageIndexChanging="GridViewCoordinator_PageIndexChanging"
                OnRowCommand="GridViewCoordinator_RowCommand"
                OnRowDataBound="GridViewCoordinator_RowDataBound">
                <Columns>
                    <asp:BoundField DataField="ClaimId" HeaderText="Claim ID" ItemStyle-Width="140px" />
                    <asp:BoundField DataField="Type" HeaderText="Type" ItemStyle-Width="120px" />
                    <asp:BoundField DataField="Name" HeaderText="Name" ItemStyle-Width="130px" />
                    <asp:BoundField DataField="Surname" HeaderText="Surname" ItemStyle-Width="130px" />
                    <asp:BoundField DataField="Amount" HeaderText="Amount" DataFormatString="R{0:N2}" ItemStyle-Width="110px" />
                    <asp:BoundField DataField="Date" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" ItemStyle-Width="120px" />

                    <asp:TemplateField HeaderText="Status" ItemStyle-Width="140px">
                        <ItemTemplate>
                            <%-- css class derives from status value (lowercase) --%>
                            <span class='<%# "status-badge " + (Eval("Status") == null ? "" : Eval("Status").ToString().ToLower()) %>'>
                                <%# Eval("Status") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Feedback">
                        <ItemTemplate>
                            <div class="feedback-read">
                                <%# String.IsNullOrEmpty(Convert.ToString(Eval("Feedback"))) ? "<em class='muted'>No feedback</em>" : Server.HtmlEncode(Convert.ToString(Eval("Feedback"))) %>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>

                    <asp:TemplateField HeaderText="Actions" ItemStyle-Width="160px">
                        <ItemTemplate>
                            <div class="row-actions">
                                <%-- Approve/Reject are LinkButtons that execute RowCommand in code-behind --%>
                                <asp:LinkButton ID="ApproveBtn" runat="server" CommandName="Approve" CommandArgument='<%# Eval("ClaimId") %>' CssClass="action-approve">Approve</asp:LinkButton>
                                <asp:LinkButton ID="RejectBtn" runat="server" CommandName="Reject" CommandArgument='<%# Eval("ClaimId") %>' CssClass="action-reject">Reject</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </section>

        <asp:Label ID="CoordinatorStatus" runat="server" CssClass="status-message" />
    </main>

    <style>
        /* High-level, clean dashboard visuals */
        .dashboard-container { max-width:1200px; margin:20px auto; padding:22px; font-family:"Segoe UI", Roboto, Arial, sans-serif; background:#f8fbff; border-radius:10px; }
        .dashboard-header { display:flex; justify-content:space-between; align-items:flex-end; gap:12px; margin-bottom:18px; }
        .dashboard-title { margin:0; font-size:26px; color:#0b3958; font-weight:800; }
        .dashboard-sub { margin:4px 0 0; color:#566b7a; }

        .dashboard-actions { display:flex; gap:8px; align-items:center; }
        .role-label { color:#1b4f9c; font-weight:700; }

        .metrics-row { display:flex; gap:12px; margin-bottom:18px; flex-wrap:wrap; }
        .metric { background:#fff; padding:12px 16px; border-radius:10px; box-shadow:0 8px 20px rgba(7,22,45,0.04); border:1px solid #e8f0f9; min-width:140px; }
        .metric-title { font-size:12px; color:#4a5966; font-weight:700; margin-bottom:6px; }
        .metric-value { font-size:20px; font-weight:800; color:#0b3958; }

        .metric.approved { background:#f3fbf6; border-color:#e6f6ea; }
        .metric.pending { background:#fff9ec; border-color:#fff1d1; }
        .metric.rejected { background:#fff6f6; border-color:#fde8e8; }

        .grid-card, .grid-card .claim-table { width:100%; }
        .claim-table { width:100%; border-collapse:collapse; background:#ffffff; border-radius:8px; overflow:hidden; box-shadow:0 6px 16px rgba(7,22,45,0.03); }
        .claim-table th { text-align:left; padding:12px; background:#fbfdff; border-bottom:1px solid #eef6fb; color:#123241; font-weight:700; }
        .claim-table td { padding:12px; border-bottom:1px solid #f2f6f8; vertical-align:middle; color:#22313a; }

        .status-badge { display:inline-block; padding:6px 10px; border-radius:999px; font-weight:800; min-width:80px; text-align:center; }
        .status-badge.approved { color:#1b8a3e; background:rgba(27,138,62,0.06); border:1px solid rgba(27,138,62,0.12); }
        .status-badge.rejected { color:#c43a3a; background:rgba(196,58,58,0.06); border:1px solid rgba(196,58,58,0.12); }
        .status-badge.pending { color:#b67f00; background:rgba(182,127,0,0.06); border:1px solid rgba(182,127,0,0.1); }

        .feedback-read { color:#30383f; font-size:14px; max-width:420px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }

        .row-actions { display:flex; gap:8px; align-items:center; }
        .action-approve { color:#1b8a3e; font-weight:700; text-decoration:none; }
        .action-reject { color:#c43a3a; font-weight:700; text-decoration:none; }

        .status-message { margin-top:12px; color:#0b3958; font-weight:700; display:block; }
        .mini-btn { padding:6px 8px; border-radius:6px; background:#eef7ff; border:1px solid #dfeffd; color:#1b4f9c; cursor:pointer; }

        @media (max-width:980px) {
            .dashboard-header { flex-direction:column; align-items:flex-start; gap:8px; }
            .metrics-row { flex-direction:column; }
            .metric { width:100%; }
            .claim-table td { padding:10px; }
        }
    </style>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            // placeholder for future client-side UX
        });
    </script>
</asp:Content>