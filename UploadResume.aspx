<%@ Page Title="Upload Resume" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="UploadResume.aspx.cs" Inherits="Placement_Automation.UploadResume" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* =============================================
           UPLOAD RESUME PAGE - BLUE THEME
           Larger fonts for better readability
        ============================================= */
        
        /* Main container */
        .upload-wrapper {
            width: 100%;
            max-width: 100%;
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            overflow-x: hidden;
        }

        .upload-body {
            padding: 20px;
            width: 100%;
            box-sizing: border-box;
        }

        /* Page Header - Blue gradient theme */
        .page-header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            padding: 25px 30px;
            border-radius: 15px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 15px;
            width: 100%;
            box-sizing: border-box;
        }

        .page-header h2 {
            color: white;
            font-size: 1.8rem;
            margin: 0;
            font-weight: 600;
        }

        .page-header p {
            color: rgba(255, 255, 255, 0.9);
            margin: 8px 0 0 0;
            font-size: 0.95rem;
        }

        .back-link {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            padding: 10px 22px;
            border-radius: 8px;
            text-decoration: none;
            transition: all 0.3s ease;
            font-size: 0.95rem;
            font-weight: 500;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .back-link:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-2px);
            color: white;
            text-decoration: none;
        }

        /* Upload Container */
        .upload-container {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
            width: 100%;
            box-sizing: border-box;
        }

        /* Search Section */
        .search-section {
            background: #f8fafc;
            border-radius: 12px;
            padding: 20px 25px;
            margin-bottom: 25px;
            border: 1px solid #e2e8f0;
        }

        .search-title {
            font-size: 1.1rem;
            color: #1e293b;
            margin-bottom: 15px;
            font-weight: 600;
        }

        .search-box {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .search-box input {
            flex: 1;
            min-width: 280px;
            padding: 12px 16px;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            font-size: 0.95rem;
            transition: all 0.2s ease;
            box-sizing: border-box;
            font-family: inherit;
        }

        .search-box input:focus {
            border-color: #1976d2;
            outline: none;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        .search-box button {
            padding: 12px 28px;
            background: #003366;
            color: white;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.2s ease;
            font-size: 0.95rem;
            font-family: inherit;
        }

        .search-box button:hover {
            background: #002244;
            transform: translateY(-2px);
        }

        .btn-clear {
            background: #64748b !important;
        }

        .btn-clear:hover {
            background: #475569 !important;
        }

        /* Student Grid */
        .student-grid {
            overflow-x: auto;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            margin-bottom: 25px;
            width: 100%;
            box-sizing: border-box;
        }

        .gridview {
            width: 100%;
            border-collapse: collapse;
            background: white;
            font-size: 0.9rem;
            min-width: 900px;
        }

        .gridview th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 15px 12px;
            font-weight: 600;
            text-align: left;
            font-size: 0.9rem;
            white-space: nowrap;
        }

        .gridview td {
            padding: 14px 12px;
            border-bottom: 1px solid #e2e8f0;
            vertical-align: middle;
            color: #334155;
            font-size: 0.9rem;
        }

        .gridview tr:hover {
            background: #eef2ff;
        }

        .gridview tr:last-child td {
            border-bottom: none;
        }

        /* Resume Cell */
        .resume-cell {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .current-resume {
            display: inline-block;
            padding: 6px 14px;
            background: #e3f2fd;
            color: #1976d2;
            border-radius: 20px;
            font-size: 0.85rem;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.2s ease;
        }

        .current-resume:hover {
            background: #bbdefb;
            color: #1565c0;
            text-decoration: none;
            transform: translateY(-1px);
        }

        .no-resume {
            color: #94a3b8;
            font-style: italic;
            font-size: 0.85rem;
        }

        /* File Upload */
        .file-upload {
            display: flex;
            flex-direction: column;
            gap: 8px;
            min-width: 200px;
        }

        .file-upload input[type="file"] {
            padding: 8px 12px;
            border: 1px dashed #1976d2;
            border-radius: 8px;
            background: #f8fafc;
            width: 100%;
            cursor: pointer;
            font-size: 0.85rem;
            box-sizing: border-box;
            font-family: inherit;
        }

        .file-upload input[type="file"]:hover {
            background: #e3f2fd;
        }

        .btn-upload {
            background: #10b981;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            font-size: 0.85rem;
            transition: all 0.2s ease;
            white-space: nowrap;
            font-family: inherit;
        }

        .btn-upload:hover {
            background: #059669;
            transform: translateY(-1px);
        }

        .btn-upload:disabled {
            background: #94a3b8;
            cursor: not-allowed;
            transform: none;
        }

        /* Status Badges */
        .status-badge {
            display: inline-block;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
        }

        .badge-success {
            background: #d1fae5;
            color: #065f46;
        }

        .badge-warning {
            background: #fef3c7;
            color: #92400e;
        }

        .badge-info {
            background: #e3f2fd;
            color: #1976d2;
        }

        /* Message Panel */
        .message-panel {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            animation: slideIn 0.3s ease;
            font-size: 0.95rem;
            font-weight: 500;
        }

        @keyframes slideIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .message-success {
            background: #d1fae5;
            color: #065f46;
            border-left: 5px solid #10b981;
        }

        .message-error {
            background: #fee2e2;
            color: #991b1b;
            border-left: 5px solid #ef4444;
        }

        .message-info {
            background: #e3f2fd;
            color: #1e40af;
            border-left: 5px solid #1976d2;
        }

        /* Statistics Badge */
        .stats-badge {
            background: #f1f5f9;
            color: #1e293b;
            padding: 12px 20px;
            border-radius: 12px;
            font-size: 0.95rem;
            display: inline-block;
            margin-top: 10px;
            border-left: 4px solid #1976d2;
            font-weight: 500;
        }

        /* Empty Message */
        .empty-message {
            text-align: center;
            padding: 50px;
            color: #64748b;
        }

        .empty-message i {
            font-size: 4rem;
            display: block;
            margin-bottom: 15px;
        }

        .empty-message h3 {
            font-size: 1.3rem;
            margin-bottom: 10px;
            color: #334155;
        }

        .empty-message p {
            font-size: 0.95rem;
        }

        /* Pager Styles */
        .pager {
            padding: 15px;
            text-align: center;
            background: white;
            border-top: 1px solid #e2e8f0;
        }

        .pager a, .pager span {
            padding: 8px 14px;
            margin: 0 3px;
            border-radius: 8px;
            text-decoration: none;
            display: inline-block;
            transition: all 0.2s ease;
            font-size: 0.85rem;
            font-weight: 500;
        }

        .pager a {
            background: #f1f5f9;
            color: #334155;
            border: 1px solid #e2e8f0;
        }

        .pager a:hover {
            background: #1976d2;
            color: white;
            border-color: #1976d2;
        }

        .pager span {
            background: #1976d2;
            color: white;
            border: 1px solid #1976d2;
        }

        /* Responsive Design */
        @media screen and (min-width: 768px) {
            .upload-body {
                padding: 25px;
            }
            
            .upload-container {
                padding: 30px;
            }
        }

        @media screen and (max-width: 767px) {
            .upload-body {
                padding: 15px;
            }
            
            .page-header {
                flex-direction: column;
                text-align: center;
                padding: 20px;
            }
            
            .page-header h2 {
                font-size: 1.5rem;
            }
            
            .search-box {
                flex-direction: column;
            }
            
            .search-box input {
                width: 100%;
                min-width: auto;
            }
            
            .search-box button {
                width: 100%;
            }
            
            .gridview th, .gridview td {
                padding: 10px 8px;
                font-size: 0.8rem;
            }
            
            .file-upload {
                min-width: 160px;
            }
            
            .btn-upload {
                font-size: 0.8rem;
                padding: 6px 12px;
            }
            
            .current-resume {
                font-size: 0.75rem;
                padding: 4px 10px;
            }
            
            .status-badge {
                font-size: 0.75rem;
                padding: 4px 10px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Page Header -->
    <div class="upload-wrapper">
        <div class="upload-body">
            <div class="page-header">
                <div>
                    <h2>📄 Upload Student Resumes</h2>
                    <p>Upload or update resumes for students in your department</p>
                </div>
                <a href="DepartmentDashboard.aspx" class="back-link">← Back to Dashboard</a>
            </div>

            <!-- Message Panel -->
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="message-panel">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- Upload Container -->
            <div class="upload-container">
                <!-- Search Box -->
                <div class="search-section">
                    <div class="search-title">🔍 Search Students</div>
                    <div class="search-box">
                        <asp:TextBox ID="txtSearch" runat="server" placeholder="Search by name, register number, or roll number..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" OnClick="btnSearch_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn-clear" OnClick="btnClear_Click" />
                    </div>
                </div>

                <!-- Student Grid -->
                <div class="student-grid">
                    <asp:GridView ID="gvStudents" runat="server" AutoGenerateColumns="False" 
                        DataKeyNames="StudentID" CssClass="gridview" GridLines="None" Width="100%"
                        AllowPaging="True" PageSize="10" OnPageIndexChanging="gvStudents_PageIndexChanging"
                        EmptyDataText="No students found." ShowHeaderWhenEmpty="True">
                        <Columns>
                            <asp:BoundField DataField="Register_No" HeaderText="Register No" />
                            <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                            <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                            <asp:BoundField DataField="Year" HeaderText="Year" />
                            <asp:BoundField DataField="Course" HeaderText="Course" />
                            <asp:TemplateField HeaderText="Current Resume">
                                <ItemTemplate>
                                    <div class="resume-cell">
                                        <asp:HyperLink ID="lnkResume" runat="server" 
                                            NavigateUrl='<%# Eval("ResumePath") %>' 
                                            Target="_blank" 
                                            Visible='<%# !String.IsNullOrEmpty(Eval("ResumePath").ToString()) %>'
                                            CssClass="current-resume">
                                            📄 View Resume
                                        </asp:HyperLink>
                                        <asp:Label ID="lblNoResume" runat="server" 
                                            Text="No resume uploaded" 
                                            CssClass="no-resume"
                                            Visible='<%# String.IsNullOrEmpty(Eval("ResumePath").ToString()) %>' />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Upload New Resume">
                                <ItemTemplate>
                                    <div class="file-upload">
                                        <asp:FileUpload ID="fuResume" runat="server" accept=".pdf" />
                                        <asp:Button ID="btnUpload" runat="server" 
                                            Text="Upload" 
                                            CssClass="btn-upload" 
                                            CommandName="UploadResume" 
                                            CommandArgument='<%# Eval("StudentID") %>'
                                            OnClick="btnUpload_Click" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <asp:Label ID="lblStatus" runat="server" 
                                        Text='<%# !String.IsNullOrEmpty(Eval("ResumePath").ToString()) ? "✓ Uploaded" : "⏳ Pending" %>'
                                        CssClass='<%# !String.IsNullOrEmpty(Eval("ResumePath").ToString()) ? "status-badge badge-success" : "status-badge badge-warning" %>' />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div class="empty-message">
                                <i>👥</i>
                                <h3>No students found</h3>
                                <p>There are no students in your department matching your search criteria.</p>
                            </div>
                        </EmptyDataTemplate>
                        <PagerSettings Mode="NumericFirstLast" FirstPageText="First" LastPageText="Last" />
                        <PagerStyle CssClass="pager" HorizontalAlign="Center" />
                    </asp:GridView>
                </div>

                <!-- Statistics -->
                <asp:Panel ID="pnlStats" runat="server" CssClass="stats-badge" Visible="false">
                    <asp:Label ID="lblStats" runat="server" />
                </asp:Panel>
            </div>
        </div>
    </div>
</asp:Content>