<%@ Page Title="Contact" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Claims.aspx.cs" Inherits="BACKENDPART2.Contact" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main aria-labelledby="title" class="claims-container">
        <header class="claims-header-row">
            <h1 class="claims-header">Claims</h1>

            <div class="claims-header-meta">
                <div class="claims-stats">
                    <span class="stat-label">Total claims</span>
                    <span class="stat-value"><%= (Session["ClaimsList"] as System.Collections.Generic.List<BACKENDPART2.Claim>) != null ? ((System.Collections.Generic.List<BACKENDPART2.Claim>)Session["ClaimsList"]).Count.ToString() : "0" %></span>
                </div>

                <div class="claims-legend" aria-hidden="false" title="Legend">
                    <span class="legend-item"><span class="status-dot approved"></span> Approved</span>
                    <span class="legend-item"><span class="status-dot pending"></span> Pending</span>
                    <span class="legend-item"><span class="status-dot rejected"></span> Rejected</span>
                </div>
            </div>
        </header>

        <div class="claims-controls">
            <asp:TextBox ID="SearchBox" runat="server" CssClass="search-input" placeholder="Search by type, status, ID, name..."></asp:TextBox>
            <asp:DropDownList ID="FilterType" runat="server" CssClass="filter-select">
                <asp:ListItem Text="All Types" Value="" Selected="True" />
                <asp:ListItem Text="Lectures" Value="Lectures" />
                <asp:ListItem Text="Tutors" Value="Tutors" />
                <asp:ListItem Text="Managers" Value="Managers" />
            </asp:DropDownList>
            <asp:Button ID="SearchButton" runat="server" Text="Search" CssClass="btn btn-primary" OnClick="SearchButton_Click" />
            <asp:Button ID="ClearButton" runat="server" Text="Clear" CssClass="btn btn-outline" OnClientClick="clearFilters(); return false;" />
        </div>

        <asp:UpdatePanel ID="upClaims" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <asp:Timer ID="RefreshTimer" runat="server" Interval="10000" OnTick="RefreshTimer_Tick" Enabled="true" />
                <section class="claims-table-wrap">
                    <asp:GridView ID="GridViewClaims" runat="server" AutoGenerateColumns="false" CssClass="claim-table" AllowPaging="true" PageSize="10"
                        OnPageIndexChanging="GridViewClaims_PageIndexChanging" OnRowCommand="GridViewClaims_RowCommand" OnRowDataBound="GridViewClaims_RowDataBound" DataKeyNames="ClaimId">
                        <Columns>
                            <asp:BoundField DataField="ClaimId" HeaderText="Claim ID" ItemStyle-Width="160px" />
                            <asp:BoundField DataField="Type" HeaderText="Type" ItemStyle-Width="120px" />
                            <asp:BoundField DataField="Name" HeaderText="Name" ItemStyle-Width="140px" />
                            <asp:BoundField DataField="Surname" HeaderText="Surname" ItemStyle-Width="140px" />
                            <asp:BoundField DataField="Amount" HeaderText="Amount" DataFormatString="R{0:N2}" ItemStyle-Width="110px" />
                            <asp:BoundField DataField="Date" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd}" ItemStyle-Width="120px" />
                            <asp:TemplateField HeaderText="Status" ItemStyle-Width="120px">
                                <ItemTemplate>
                                    <span class='<%# "status-badge " + (Eval("Status") == null ? "" : Eval("Status").ToString().ToLower()) %>'>
                                        <%# Eval("Status") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Feedback">
                                <ItemTemplate>
                                    <div class="feedback-block">
                                        <asp:TextBox ID="FeedbackTextBox" runat="server" Text='<%# Eval("Feedback") ?? String.Empty %>' Width="100%" CssClass="feedback-edit"></asp:TextBox>
                                        <asp:Button ID="SaveFeedbackBtn" runat="server" Text="Save" CommandName="SaveFeedback" CommandArgument='<%# Eval("ClaimId") %>' CssClass="mini-btn" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Actions" ItemStyle-Width="140px">
                                <ItemTemplate>
                                    <div class="row-actions">
                                        <asp:LinkButton ID="ApproveBtn" runat="server" CommandName="Approve" CommandArgument='<%# Eval("ClaimId") %>' CssClass="action-approve">Approve</asp:LinkButton>
                                        <asp:LinkButton ID="RejectBtn" runat="server" CommandName="Reject" CommandArgument='<%# Eval("ClaimId") %>' CssClass="action-reject">Reject</asp:LinkButton>
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </section>
            </ContentTemplate>
            <Triggers>
                <asp:AsyncPostBackTrigger ControlID="RefreshTimer" EventName="Tick" />
            </Triggers>
        </asp:UpdatePanel>

        <div class="export-area">
            <asp:Button ID="ExportButton" runat="server" Text="Export to CSV" CssClass="btn btn-outline" OnClick="ExportButton_Click" />
            <asp:Label ID="StatusLabel" runat="server" CssClass="status-message" />
        </div>
    </main>

    <style>
        /* High-level intuitive design */
        .claims-container { max-width:1200px; margin:20px auto; padding:20px; font-family:"Segoe UI", Roboto, Arial, sans-serif; background:linear-gradient(180deg,#f7fbff 0,#ffffff 60%); border-radius:8px; }
        .claims-header-row { display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; gap:12px; }
        .claims-header { margin:0; font-size:28px; color:#0b3958; font-weight:700; }
        .claims-header-meta { display:flex; gap:12px; align-items:center; }
        .claims-stats { background:#e9f2ff; padding:8px 12px; border-radius:8px; color:#0b3b6f; font-weight:700; display:flex; align-items:center; gap:8px; }
        .claims-stats .stat-value { font-size:18px; padding-left:6px; }

        .claims-legend { display:flex; gap:10px; align-items:center; font-size:13px; color:#334155; }
        .legend-item { display:flex; gap:6px; align-items:center; }
        .status-dot { width:12px; height:12px; border-radius:50%; display:inline-block; box-shadow:0 1px 3px rgba(0,0,0,0.06); }
        .status-dot.approved { background:#20a03c; }   /* green */
        .status-dot.pending { background:#e9b800; }    /* yellow */
        .status-dot.rejected { background:#e03b3b; }   /* red */

        .claims-controls { display:flex; gap:10px; align-items:center; margin:12px 0; }
        .search-input, .filter-select { padding:10px 12px; border-radius:8px; border:1px solid #e6eef6; min-width:220px; }
        .btn { padding:8px 12px; border-radius:8px; cursor:pointer; border:1px solid transparent; font-weight:600; }
        .btn-primary { background:#1b4f9c; color:#fff; }
        .btn-outline { background:#fff; color:#1b4f9c; border:1px solid #d7e3f6; }

        .claims-table-wrap { background:#fff; padding:12px; border-radius:10px; border:1px solid #eef1f3; box-shadow:0 8px 24px rgba(15,35,70,0.04); }
        .claim-table { width:100%; border-collapse:collapse; }
        .claim-table th, .claim-table td { padding:12px 10px; border-bottom:1px solid #f2f4f6; text-align:left; vertical-align:middle; }
        .claim-table th { background:#fbfdff; font-weight:700; color:#213445; }

        .status-badge { font-weight:800; padding:6px 10px; border-radius:999px; display:inline-block; min-width:72px; text-align:center; }
        .status-badge.approved { background:rgba(32,160,60,0.08); color:#108834; border:1px solid rgba(32,160,60,0.16); }
        .status-badge.pending { background:rgba(233,184,0,0.08); color:#a67d00; border:1px solid rgba(233,184,0,0.14); }
        .status-badge.rejected { background:rgba(224,59,59,0.06); color:#b51f1f; border:1px solid rgba(224,59,59,0.12); }

        .feedback-block { display:flex; gap:8px; align-items:flex-start; flex-direction:column; }
        .feedback-edit { min-height:36px; padding:8px; border-radius:6px; border:1px solid #e6eef6; width:100%; }
        .mini-btn { padding:6px 8px; border-radius:6px; margin-top:6px; align-self:flex-start; }

        .row-actions { display:flex; gap:8px; align-items:center; }
        .action-approve { color:#1b8a3e; font-weight:700; text-decoration:none; }
        .action-reject { color:#c43a3a; font-weight:700; text-decoration:none; }

        .export-area { margin-top:12px; display:flex; gap:12px; align-items:center; }
        .status-message { color:#1b4f9c; font-weight:700; }

        @media (max-width: 980px) {
            .claims-container { padding:12px; }
            .claims-controls { flex-direction:column; align-items:stretch; }
            .search-input { width:100%; }
            .filter-select { width:100%; }
            .row-actions { flex-wrap:wrap; }
        }
    </style>

    <script>
        function clearFilters() {
            var s = document.querySelector('.search-input');
            if (s) s.value = '';
            var sel = document.querySelector('.filter-select');
            if (sel) sel.selectedIndex = 0;
        }
    </script>
</asp:Content>