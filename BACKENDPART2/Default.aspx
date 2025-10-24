<%@ Page Title="Home Page" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="BACKENDPART2._Default" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="home-hero">

        <!-- left floating login bubble -->
        <aside class="login-bubble" id="loginBubble" runat="server">
            <h3 class="login-title">Sign in / Sign up</h3>

            <asp:Panel ID="PnlWelcome" runat="server" Visible="false" CssClass="welcome-panel">
                <asp:Label ID="WelcomeLabel" runat="server" Text=""></asp:Label>
                <asp:Button ID="SignOutBtn" runat="server" Text="Sign out" CssClass="btn btn-outline" OnClick="SignOutBtn_Click" />
            </asp:Panel>

            <asp:Panel ID="PnlLoginForm" runat="server">
                <asp:Label ID="LoginMsg" runat="server" CssClass="login-msg" />
                <asp:TextBox ID="LoginName" runat="server" CssClass="form-control" placeholder="Full name"></asp:TextBox>
                <asp:RequiredFieldValidator ID="NameReq" runat="server" ControlToValidate="LoginName" ErrorMessage="Name required" ForeColor="Red" Display="Dynamic" />

                <asp:TextBox ID="PasswordBox" runat="server" TextMode="Password" CssClass="form-control" placeholder="Password"></asp:TextBox>
                <asp:RequiredFieldValidator ID="PassReq" runat="server" ControlToValidate="PasswordBox" ErrorMessage="Password required" ForeColor="Red" Display="Dynamic" />

                <asp:RegularExpressionValidator ID="PassPattern" runat="server"
                    ControlToValidate="PasswordBox"
                    ValidationExpression="^(?=.*[!@#\$%\^&\*])(?=.{8,}).*$"
                    ErrorMessage="Min 8 chars and include a special character." ForeColor="Red" Display="Dynamic" />

                <asp:Button ID="LoginButton" runat="server" Text="Create Account" CssClass="btn btn-primary" OnClick="LoginButton_Click" />

                <div class="socials">
                    <asp:Button ID="GoogleBtn" runat="server" Text="Sign in with Google" CssClass="social google" OnClick="SocialSignIn_Click" CommandArgument="Google" />
                    <asp:Button ID="PhoneBtn" runat="server" Text="Sign in with Phone" CssClass="social phone" OnClick="SocialSignIn_Click" CommandArgument="Phone" />
                    <asp:Button ID="AppleBtn" runat="server" Text="Continue with Apple" CssClass="social apple" OnClick="SocialSignIn_Click" CommandArgument="Apple" />
                    <asp:Button ID="MicrosoftBtn" runat="server" Text="Continue with Microsoft" CssClass="social ms" OnClick="SocialSignIn_Click" CommandArgument="Microsoft" />
                </div>
            </asp:Panel>

        </aside>

        <section class="hero container text-center" aria-labelledby="aspnetTitle">
            <h1 id="aspnetTitle" class="hero-title">CLAIM SMARTER</h1>

            <asp:Panel ID="PnlTopWelcome" runat="server" Visible="false">
                <h2 id="TopWelcome" class="welcome-top" runat="server"></h2>
            </asp:Panel>

            <p class="hero-lead">Welcome to SMART CLAIMER — an easy, secure way for Lecturers, Tutors and Program Managers to submit, track and review academic claims.</p>
            <p>
                <asp:HyperLink ID="GetStartedLink" runat="server" NavigateUrl="About.aspx" CssClass="btn btn-primary btn-lg" Role="button" aria-label="Get started - submit a claim">Get started</asp:HyperLink>
                &nbsp;
                <asp:HyperLink ID="ReviewLink" runat="server" NavigateUrl="Claims.aspx" CssClass="btn btn-outline btn-lg" Role="button" aria-label="Review claims">Review Claims</asp:HyperLink>
                <asp:Label ID="ClaimsCountLabel" runat="server" CssClass="claims-count" Text="0" />
            </p>
        </section>

        <section class="container roles-section" aria-labelledby="rolesTitle">
            <h2 id="rolesTitle" class="section-title">Who uses SMART CLAIMER?</h2>

            <div class="roles-grid" role="list">
                <article class="role-card" aria-labelledby="lecturerTitle" role="listitem">
                    <h3 id="lecturerTitle" class="role-title">Lecturers</h3>
                    <p class="role-desc">Submit claims for teaching materials, travel, or event costs. Track claim status and receive feedback directly through the platform.</p>
                    <div class="role-actions">
                        <asp:HyperLink runat="server" NavigateUrl="About.aspx?role=Lecturer" CssClass="btn btn-outline" role="button">Submit Claim</asp:HyperLink>
                    </div>
                </article>

                <article class="role-card" aria-labelledby="tutorTitle" role="listitem">
                    <h3 id="tutorTitle" class="role-title">Tutors</h3>
                    <p class="role-desc">File smaller claims for supplies or reimbursement and monitor claim statuses when required.</p>
                    <div class="role-actions">
                        <asp:HyperLink runat="server" NavigateUrl="About.aspx?role=Tutor" CssClass="btn btn-outline" role="button">Submit Claim</asp:HyperLink>
                    </div>
                </article>

                <article class="role-card" aria-labelledby="coordinatorTitle" role="listitem">
                    <h3 id="coordinatorTitle" class="role-title">Program Manager / Coordinator</h3>
                    <p class="role-desc">Review incoming claims for your program — approve, reject or add feedback. Export lists and monitor program spend.</p>
                    <div class="role-actions">
                        <asp:HyperLink runat="server" NavigateUrl="About.aspx?role=Coordinator" CssClass="btn btn-outline" role="button">Submit Claim</asp:HyperLink>
                        <asp:HyperLink ID="ReviewLink2" runat="server" NavigateUrl="Claims.aspx" CssClass="btn btn-primary" role="button">Review Claims</asp:HyperLink>
                        <asp:Label ID="ClaimsCountLabel2" runat="server" CssClass="claims-count small" Text="0" />
                    </div>
                </article>
            </div>
        </section>

        <section class="container extra-features" aria-labelledby="featuresTitle">
            <h3 id="featuresTitle" class="features-title">Helpful features</h3>
            <ul class="features-list">
                <li>Role-based workflows (Lecturer, Tutor, Coordinator)</li>
                <li>File attachments and session-save for drafts</li>
                <li>Searchable claims history and export to CSV</li>
                <li>Responsive layout and accessible UI</li>
            </ul>
        </section>
    </main>

    <style>
        /* updated high-contrast, intuitive background and login bubble */
        .home-hero {
            background: linear-gradient(180deg,#e6f0ff 0%, #ffffff 60%);
            min-height: 100vh;
            padding: 36px 20px;
            position: relative;
        }

        /* login bubble */
        .login-bubble {
            position: fixed;
            left: 18px;
            top: 90px;
            width: 280px;
            background: #ffffff;
            border-radius: 12px;
            padding: 14px;
            box-shadow: 0 12px 36px rgba(20,40,80,0.12);
            border: 1px solid rgba(30,60,120,0.06);
            z-index: 1200;
            font-family: "Segoe UI", Roboto, Arial, sans-serif;
        }
        .login-bubble .login-title { margin:0 0 8px 0; font-size:18px; color:#1b4f9c; }
        .login-bubble .form-control { width:100%; padding:8px 10px; margin:8px 0; border:1px solid #e3e7ea; border-radius:6px; }
        .login-bubble .btn { width:100%; padding:8px 10px; border-radius:8px; margin-top:6px; }
        .login-bubble .social { width:100%; margin-top:6px; padding:8px 10px; border-radius:8px; text-align:left; }
        .login-msg { color:#c44; font-size:13px; display:block; margin-bottom:6px; }

        .welcome-top { color:#0b3b6f; margin: 8px 0 0; }

        @media (max-width:900px){
            .login-bubble { position: static; width:auto; margin-bottom:12px; box-shadow:none; border:none; }
        }
    </style>

    <script>
        // client-side quick validation and UX
        function validateLogin() {
            var name = document.getElementById('<%= LoginName.ClientID %>').value.trim();
            var pass = document.getElementById('<%= PasswordBox.ClientID %>').value;
            var msg = '';

            if (!name) msg = 'Enter your name';
            if (!pass) msg = 'Enter a password';
            if (pass && pass.length < 8) msg = 'Password must be at least 8 characters';
            var specialRe = /[!@#\$%\^&\*(),.?":{}|<>]/;
            if (pass && !specialRe.test(pass)) msg = 'Password must include a special character';

            var lbl = document.getElementById('<%= LoginMsg.ClientID %>');
            if (msg) {
                lbl.innerText = msg;
                return false;
            }
            lbl.innerText = '';
            return true;
        }
    </script>
</asp:Content>