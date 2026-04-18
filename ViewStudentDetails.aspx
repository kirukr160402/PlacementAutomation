<%@ Page Title="View My Details" Language="C#" MasterPageFile="~/Student.Master" AutoEventWireup="true" CodeBehind="ViewStudentDetails.aspx.cs" Inherits="Placement_Automation.ViewStudentDetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        .container {
            max-width: 1000px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
        }

        .header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .header h2 {
            font-size: 2em;
            margin-bottom: 10px;
        }

        .header p {
            font-size: 1em;
            opacity: 0.9;
        }

        .form-body {
            padding: 30px;
        }

        .profile-section {
            background: #f5f9ff;
            padding: 25px;
            border-radius: 15px;
            margin-bottom: 25px;
            border: 2px solid #e0e7ff;
        }

        .profile-section h3 {
            color: #1e3c72;
            margin-bottom: 20px;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
        }

        .info-card {
            background: white;
            padding: 15px;
            border-radius: 12px;
            border: 1px solid #e0e7ff;
        }

        .info-label {
            font-weight: 600;
            color: #1e3c72;
            font-size: 0.85em;
            margin-bottom: 5px;
        }

        .info-value {
            color: #333;
            font-size: 1.1em;
            font-weight: 500;
        }

        .btn-back {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 10px 25px;
            border-radius: 30px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .btn-back:hover {
            background: #e3f2fd;
            transform: translateX(-3px);
        }

        .resume-link {
            color: #1976d2;
            text-decoration: none;
            font-weight: 500;
        }

        .resume-link:hover {
            text-decoration: underline;
        }

        @media screen and (max-width: 768px) {
            .form-body {
                padding: 20px;
            }
            .info-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>👤 My Profile</h2>
            <p>View your personal and academic details</p>
        </div>

        <div class="form-body">
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- Personal Information -->
            <div class="profile-section">
                <h3><i>📋</i> Personal Information</h3>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">Full Name</div>
                        <div class="info-value"><asp:Label ID="lblFullName" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Register Number</div>
                        <div class="info-value"><asp:Label ID="lblRegisterNo" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Roll Number</div>
                        <div class="info-value"><asp:Label ID="lblRollNo" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Gender</div>
                        <div class="info-value"><asp:Label ID="lblGender" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Email</div>
                        <div class="info-value"><asp:Label ID="lblEmail" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Contact Number</div>
                        <div class="info-value"><asp:Label ID="lblContactNo" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Aadhar Number</div>
                        <div class="info-value"><asp:Label ID="lblAadharNo" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Community</div>
                        <div class="info-value"><asp:Label ID="lblCommunity" runat="server" /></div>
                    </div>
                </div>
            </div>

            <!-- Academic Information -->
            <div class="profile-section">
                <h3><i>🎓</i> Academic Information</h3>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">Course</div>
                        <div class="info-value"><asp:Label ID="lblCourse" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Department</div>
                        <div class="info-value"><asp:Label ID="lblDepartment" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Year</div>
                        <div class="info-value"><asp:Label ID="lblYear" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Batch</div>
                        <div class="info-value"><asp:Label ID="lblBatch" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">10th Percentage</div>
                        <div class="info-value"><asp:Label ID="lbl10thPercent" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">12th Percentage</div>
                        <div class="info-value"><asp:Label ID="lbl12thPercent" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">CGPA</div>
                        <div class="info-value"><asp:Label ID="lblCGPA" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Backlogs</div>
                        <div class="info-value"><asp:Label ID="lblBacklogs" runat="server" /></div>
                    </div>
                </div>
            </div>

            <!-- Resume -->
            <div class="profile-section">
                <h3><i>📄</i> Resume</h3>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">Resume</div>
                        <div class="info-value">
                            <asp:HyperLink ID="hlResume" runat="server" CssClass="resume-link" Target="_blank">📄 View Resume</asp:HyperLink>
                            <asp:Label ID="lblNoResume" runat="server" Text="No resume uploaded" Visible="false" />
                        </div>
                    </div>
                </div>
            </div>

            <div style="text-align: center; margin-top: 20px;">
                <a href="StudentDashboard.aspx" class="btn-back">← Back to Dashboard</a>
            </div>
        </div>
    </div>
</asp:Content>