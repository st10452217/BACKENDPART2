using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.HtmlControls;

namespace BACKENDPART2
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                UpdateClaimsCount();
                ApplySessionWelcome();
            }
            else
            {
                // still ensure welcome displayed after postbacks
                ApplySessionWelcome();
            }
        }

        private void UpdateClaimsCount()
        {
            try
            {
                var list = Session["ClaimsList"] as List<Claim>;
                int count = list?.Count ?? 0;

                // safe set (controls may be null if designer not generated)
                if (ClaimsCountLabel != null) ClaimsCountLabel.Text = count.ToString();
                if (ClaimsCountLabel2 != null) ClaimsCountLabel2.Text = count.ToString();

                // highlight review link if claims exist
                if (count > 0 && ReviewLink != null)
                {
                    ReviewLink.CssClass = "btn btn-primary btn-lg";
                }
            }
            catch
            {
                // swallow to avoid breaking page rendering; log if you have logging
            }
        }

        private void ApplySessionWelcome()
        {
            var user = Session["UserName"] as string;
            bool hasUser = !string.IsNullOrEmpty(user);

            // Guard every server control access
            if (PnlLoginForm != null) PnlLoginForm.Visible = !hasUser;
            if (PnlWelcome != null) PnlWelcome.Visible = hasUser;
            if (PnlTopWelcome != null) PnlTopWelcome.Visible = hasUser;

            if (hasUser)
            {
                if (WelcomeLabel != null) WelcomeLabel.Text = $"Welcome {Server.HtmlEncode(user)}, get ready to claim smarter!!";
                // TopWelcome is an HtmlGenericControl (h2) in markup
                var top = TopWelcome as HtmlGenericControl;
                if (top != null) top.InnerText = $"Welcome {user}, get ready to claim smarter!!";
            }
            else
            {
                if (WelcomeLabel != null) WelcomeLabel.Text = string.Empty;
                var top = TopWelcome as HtmlGenericControl;
                if (top != null) top.InnerText = string.Empty;
            }
        }

        protected void LoginButton_Click(object sender, EventArgs e)
        {
            // server-side validation (same rules as client)
            var name = (LoginName != null ? (LoginName.Text ?? "") : "").Trim();
            var pass = PasswordBox != null ? (PasswordBox.Text ?? "") : "";

            if (string.IsNullOrEmpty(name))
            {
                if (LoginMsg != null) LoginMsg.Text = "Enter your name.";
                return;
            }
            if (pass.Length < 8)
            {
                if (LoginMsg != null) LoginMsg.Text = "Password must be at least 8 characters.";
                return;
            }

            // safe special-character check: at least one non-alphanumeric
            if (!Regex.IsMatch(pass, @"[^a-zA-Z0-9]"))
            {
                if (LoginMsg != null) LoginMsg.Text = "Password must include a special character.";
                return;
            }

            // mark user as signed in (demo). Replace with real auth as needed.
            Session["UserName"] = name;
            UpdateClaimsCount();
            ApplySessionWelcome();
        }

        protected void SocialSignIn_Click(object sender, EventArgs e)
        {
            var btn = sender as System.Web.UI.WebControls.Button;
            var provider = btn?.CommandArgument ?? "External";
            // demo: create a session user name based on provider.
            Session["UserName"] = provider + " User";
            UpdateClaimsCount();
            ApplySessionWelcome();
        }

        protected void SignOutBtn_Click(object sender, EventArgs e)
        {
            Session.Remove("UserName");
            ApplySessionWelcome();
        }
    }
}