<%@ Page Title="My Placement Status" Language="C#" MasterPageFile="~/Student.Master" AutoEventWireup="true" CodeBehind="StudentApplicationStatus.aspx.cs" Inherits="Placement_Automation.StudentApplicationStatus" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        .container {
            max-width: 1200px;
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

        .status-summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .summary-card {
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            text-align: center;
        }

        .summary-card h4 {
            color: #1e3c72;
            margin-bottom: 10px;
            font-size: 1.1em;
        }

        .summary-card .number {
            font-size: 2.5em;
            font-weight: 700;
            color: #1976d2;
        }

        .table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            margin-top: 20px;
        }

        .status-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 700px;
        }

        .status-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
        }

        .status-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
        }

        .status-table tr:hover {
            background: #f5f9ff;
        }

        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            font-weight: 600;
        }

        .status-placed {
            background: #28a745;
            color: white;
        }

        .status-selected {
            background: #17a2b8;
            color: white;
        }

        .status-pending {
            background: #ffc107;
            color: #856404;
        }

        .status-rejected {
            background: #dc3545;
            color: white;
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
            margin-top: 20px;
        }

        .btn-back:hover {
            background: #e3f2fd;
            transform: translateX(-3px);
        }

        .offer-link {
            color: #28a745;
            text-decoration: none;
            font-weight: 500;
        }

        .offer-link:hover {
            text-decoration: underline;
        }

        .grid-pager {
            padding: 15px;
            text-align: center;
            background: #f5f9ff;
            border-top: 1px solid #e0e7ff;
        }

        @media screen and (max-width: 768px) {
            .form-body {
                padding: 20px;
            }
            .status-summary {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>📊 My Placement Status</h2>
            <p>Track your application and selection status</p>
        </div>

        <div class="form-body">
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- Status Summary -->
            <div class="status-summary">
                <div class="summary-card">
                    <h4>Companies Applied</h4>
                    <div class="number"><asp:Label ID="lblTotalApplied" runat="server" Text="0" /></div>
                </div>
                <div class="summary-card">
                    <h4>Selected</h4>
                    <div class="number"><asp:Label ID="lblSelected" runat="server" Text="0" /></div>
                </div>
                <div class="summary-card">
                    <h4>Placed</h4>
                    <div class="number"><asp:Label ID="lblPlaced" runat="server" Text="0" /></div>
                </div>
            </div>

            <!-- Drives Applied Table -->
            <h3 style="color: #1e3c72; margin: 20px 0 15px 0;">📋 Drives Applied</h3>
            <div class="table-container">
                <asp:GridView ID="gvDrives" runat="server" CssClass="status-table" AutoGenerateColumns="False" 
                    AllowPaging="True" PageSize="10" OnPageIndexChanging="gvDrives_PageIndexChanging"
                    EmptyDataText="You haven't applied for any drives yet.">
                    <Columns>
                        <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                        <asp:BoundField DataField="Date" HeaderText="Drive Date" />
                        <asp:BoundField DataField="Location" HeaderText="Location" />
                        <asp:BoundField DataField="Package" HeaderText="Package (LPA)" DataFormatString="{0:F2}" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <asp:Label ID="lblStatus" runat="server" 
                                    Text='<%# Eval("Status") %>' 
                                    CssClass='<%# GetStatusClass(Eval("Status").ToString()) %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Offer Letter">
                            <ItemTemplate>
                                <asp:HyperLink ID="hlOfferLetter" runat="server" 
                                    NavigateUrl='<%# Eval("OfferLetterPath") %>' 
                                    Text="📄 View Offer" 
                                    CssClass="offer-link" 
                                    Target="_blank" 
                                    Visible='<%# !string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                                <asp:Label ID="lblNoOffer" runat="server" Text="—" 
                                    Visible='<%# string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="grid-pager" />
                </asp:GridView>
            </div>

            <!-- Round-wise Status Table -->
            <h3 style="color: #1e3c72; margin: 30px 0 15px 0;">🔄 Round-wise Selection Status</h3>
            <div class="table-container">
                <asp:GridView ID="gvRounds" runat="server" CssClass="status-table" AutoGenerateColumns="False" 
                    AllowPaging="True" PageSize="10" OnPageIndexChanging="gvRounds_PageIndexChanging"
                    EmptyDataText="No round data available.">
                    <Columns>
                        <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                        <asp:BoundField DataField="RoundName" HeaderText="Round Name" />
                        <asp:BoundField DataField="SelectionDate" HeaderText="Selection Date" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <asp:Label ID="lblRoundStatus" runat="server" 
                                    Text='<%# Eval("Status") %>' 
                                    CssClass='<%# GetStatusClass(Eval("Status").ToString()) %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="grid-pager" />
                </asp:GridView>
            </div>

            <div style="text-align: center;">
                <a href="StudentDashboard.aspx" class="btn-back">← Back to Dashboard</a>
            </div>
        </div>
    </div>
</asp:Content>