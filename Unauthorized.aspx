<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Unauthorized.aspx.cs" Inherits="Placement_Automation.Unauthorized" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title>Unauthorized Access</title>
    <style type="text/css">
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            margin: 0;
            padding: 0;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .unauthorized-container {
            max-width: 500px;
            width: 90%;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            text-align: center;
            animation: slideIn 0.5s ease;
        }
        
        @keyframes slideIn {
            from {
                transform: translateY(-50px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }
        
        .unauthorized-header {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            color: white;
            padding: 40px;
        }
        
        .unauthorized-header h2 {
            font-size: 2.2em;
            margin: 0;
            font-weight: 600;
        }
        
        .unauthorized-header p {
            margin: 10px 0 0;
            opacity: 0.9;
        }
        
        .unauthorized-body {
            padding: 40px;
        }
        
        .lock-icon {
            font-size: 4em;
            margin-bottom: 20px;
        }
        
        .message-box {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 12px;
            margin: 20px 0;
            border-left: 4px solid #dc3545;
            text-align: left;
        }
        
        .message-title {
            font-weight: 700;
            color: #dc3545;
            font-size: 1.1em;
            margin-bottom: 10px;
        }
        
        .message-text {
            color: #666;
            line-height: 1.6;
            font-size: 0.95em;
        }
        
        .btn-login {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
            margin-top: 10px;
        }
        
        .btn-login:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
        }
        
        .countdown {
            color: #1976d2;
            font-weight: 600;
            margin-top: 20px;
            font-size: 0.85em;
        }
        
        .contact-info {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e0e7ff;
            font-size: 0.75em;
            color: #999;
        }
        
        @media (max-width: 480px) {
            .unauthorized-header {
                padding: 25px;
            }
            .unauthorized-header h2 {
                font-size: 1.5em;
            }
            .unauthorized-body {
                padding: 25px;
            }
            .btn-login {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="unauthorized-container">
            <div class="unauthorized-header">
                <h2>⛔ Access Denied</h2>
                <p>You do not have permission to access this page</p>
            </div>
            
            <div class="unauthorized-body">
                <div class="lock-icon">🔒</div>
                
                <div class="message-box">
                    <div class="message-title">Unauthorized Access</div>
                    <div class="message-text">
                        You are trying to access a page that requires higher privileges or a specific user role.<br /><br />
                        Please login with appropriate credentials to access this resource.
                    </div>
                </div>
                
                <asp:Button ID="btnLogin" runat="server" Text="🔐 Go to Login Page" CssClass="btn-login" OnClick="btnLogin_Click" />
                
                <div class="countdown">
                    Redirecting in <span id="countdownTimer">5</span> seconds...
                </div>
                
                <div class="contact-info">
                    If you believe this is an error, please contact the system administrator.
                </div>
            </div>
        </div>
    </form>
    
    <script type="text/javascript">
        var seconds = 5;
        var timer;
        
        function startCountdown() {
            timer = setInterval(function() {
                seconds--;
                var timerSpan = document.getElementById('countdownTimer');
                if (timerSpan) {
                    timerSpan.innerHTML = seconds;
                }
                if (seconds <= 0) {
                    clearInterval(timer);
                    window.location.href = 'Login.aspx';
                }
            }, 1000);
        }
        
        startCountdown();
    </script>
</body>
</html>