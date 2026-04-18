<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Placement_Automation.Login" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title>Login - Placement Portal</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .login-container {
            max-width: 450px;
            width: 100%;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            animation: slideUp 0.5s ease;
        }

        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .login-header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 40px;
            text-align: center;
        }

        .login-header h2 {
            font-size: 2.2em;
            margin-bottom: 10px;
            font-weight: 600;
        }

        .login-header p {
            font-size: 1.1em;
            opacity: 0.9;
        }

        .login-body {
            padding: 40px;
        }

        .form-group {
            margin-bottom: 25px;
        }

        .form-group label {
            font-weight: 600;
            color: #1e3c72;
            margin-bottom: 8px;
            display: block;
            font-size: 0.95em;
        }

        .form-group label i {
            color: #1976d2;
            margin-right: 8px;
            font-style: normal;
        }

        .input-group {
            position: relative;
        }

        .input-group input {
            width: 100%;
            padding: 15px 20px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 1em;
            transition: all 0.3s ease;
            outline: none;
        }

        .input-group input:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 4px rgba(25, 118, 210, 0.1);
        }

        .input-group input:hover {
            border-color: #003366;
        }

        .password-toggle {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            user-select: none;
            font-size: 1.2em;
        }

        .password-toggle:hover {
            color: #1976d2;
        }

        .login-btn {
            border-style: none;
            border-color: inherit;
            border-width: medium;
            width: 100%;
                color: white;
                padding: 16px;
                border-radius: 50px;
                font-size: 1.2em;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
                box-shadow: 0 4px 15px rgba(25, 118, 210, 0.3);
            margin-bottom: 0px;
        }

        .login-btn:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(25, 118, 210, 0.4);
        }

        .login-btn:active {
            transform: translateY(0);
        }

        .forgot-password {
            text-align: center;
            margin-top: 20px;
        }

        .forgot-password a {
            color: #1976d2;
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s ease;
        }

        .forgot-password a:hover {
            color: #003366;
            text-decoration: underline;
        }

        .error-message {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: shake 0.5s ease;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            10%, 30%, 50%, 70%, 90% { transform: translateX(-5px); }
            20%, 40%, 60%, 80% { transform: translateX(5px); }
        }

        .success-message {
            background: #d4edda;
            border-left: 6px solid #28a745;
            color: #155724;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .demo-credentials {
            background: #e3f2fd;
            border-radius: 12px;
            padding: 15px;
            margin-top: 25px;
            font-size: 0.9em;
        }

        .demo-credentials h4 {
            color: #1976d2;
            margin-bottom: 10px;
            font-size: 1em;
        }

        .demo-credentials p {
            color: #1e3c72;
            margin: 5px 0;
        }

        .loader {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(255, 255, 255, 0.8);
            z-index: 9999;
            justify-content: center;
            align-items: center;
            flex-direction: column;
        }

        .spinner {
            width: 50px;
            height: 50px;
            border: 5px solid #f3f3f3;
            border-top: 5px solid #1976d2;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin-bottom: 20px;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        @media screen and (max-width: 480px) {
            .login-body {
                padding: 25px;
            }
            
            .login-header {
                padding: 30px 20px;
            }
            
            .login-header h2 {
                font-size: 1.8em;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <!-- Loader -->
        <div id="loader" class="loader">
            <div class="spinner"></div>
            <div style="color: #1976d2; font-weight: 600;">Authenticating...</div>
        </div>

        <div class="login-container">
            <div class="login-header">
                <h2>🎓 Placement Portal</h2>
                <p>Login to your account</p>
            </div>

            <div class="login-body">
                <!-- Error/Success Message -->
                <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="error-message">
                    <span>⚠️</span>
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </asp:Panel>

                <!-- Username -->
                <div class="form-group">
                    <label><i>👤</i> Username</label>
                    <div class="input-group">
                        <asp:TextBox ID="txtUsername" runat="server" placeholder="Enter your username"></asp:TextBox>
                    </div>
                </div>

                <!-- Password -->
                <div class="form-group">
                    <label><i>🔒</i> Password</label>
                    <div class="input-group">
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter your password"></asp:TextBox>
                        <span class="password-toggle" onclick="togglePassword()">👁️</span>
                    </div>
                </div>

                <!-- Remember Me -->
                <div style="margin-bottom: 20px;">
                    <asp:CheckBox ID="chkRememberMe" runat="server" />
                    <asp:Label ID="lblRememberMe" runat="server" Text="Remember me" AssociatedControlID="chkRememberMe" style="color: #1e3c72; margin-left: 5px;"></asp:Label>
                </div>

                <!-- Login Button -->
                <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="login-btn" OnClick="btnLogin_Click" OnClientClick="showLoader(); return true;" />

   
            </div>
        </div>
    </form>

    <script type="text/javascript">
        function showLoader() {
            document.getElementById('loader').style.display = 'flex';
        }

        function hideLoader() {
            document.getElementById('loader').style.display = 'none';
        }

        function togglePassword() {
            var passwordField = document.getElementById('<%= txtPassword.ClientID %>');
            if (passwordField.type === "password") {
                passwordField.type = "text";
            } else {
                passwordField.type = "password";
            }
        }
    </script>
</body>
</html>
