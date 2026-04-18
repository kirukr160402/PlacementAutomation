<%@ Page Title="Add Drive" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AddDrive.aspx.cs" Inherits="Placement_Automation.AddDrive" EnableViewState="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Add Placement Drive - Placement Portal</title>
    <style type="text/css">
        /* ===== GLOBAL RESET - PREVENT HORIZONTAL SCROLL ===== */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body, form {
            overflow-x: hidden !important;
            max-width: 100% !important;
        }

        /* ===== MAIN CONTAINER - FULL WIDTH WITHOUT OVERFLOW ===== */
        .container {
            width: 100%;
            max-width: 100%;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            overflow-x: hidden !important;
        }

        /* ===== HEADER ===== */
        .header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px 25px;
            text-align: center;
        }

        .header h2 {
            font-size: 2em;
            margin-bottom: 10px;
            font-weight: 600;
            word-wrap: break-word;
        }

        .header p {
            font-size: 1em;
            opacity: 0.9;
            word-wrap: break-word;
        }

        /* ===== TAB NAVIGATION - RESPONSIVE ===== */
        .tab-container {
            background: #f5f9ff;
            padding: 20px 20px 0 20px;
            border-bottom: 2px solid #e0e7ff;
            overflow-x: auto;
            overflow-y: hidden;
            white-space: nowrap;
        }

        .tab-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .tab-btn {
            padding: 12px 25px;
            border: none;
            background: white;
            color: #1e3c72;
            font-weight: 600;
            border-radius: 30px 30px 0 0;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid #e0e7ff;
            border-bottom: none;
            font-size: 0.95em;
            white-space: nowrap;
        }

        .tab-btn.active {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            transform: translateY(-2px);
        }

        .tab-btn:hover:not(.active) {
            background: #e3f2fd;
        }

        .tab-content {
            display: none;
            padding: 25px;
        }

        .tab-content.active {
            display: block;
        }

        /* ===== FORM BODY - REDUCED PADDING ===== */
        .form-body {
            padding: 30px 25px;
            background: #ffffff;
            overflow-x: hidden;
        }

        /* ===== MESSAGE STYLES ===== */
        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            animation: slideDown 0.5s ease;
            font-weight: 500;
            word-wrap: break-word;
        }

        .msg.success {
            background: #d4edda;
            border-left: 6px solid #28a745;
            color: #155724;
        }

        .msg.error {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
        }

        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* ===== FORM GRIDS - RESPONSIVE WITHOUT OVERFLOW ===== */
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
        }

        .form-grid-2 {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
        }

        @media screen and (max-width: 768px) {
            .form-grid, .form-grid-2 {
                grid-template-columns: 1fr;
                gap: 15px;
            }
            .form-body {
                padding: 20px 15px;
            }
            .header {
                padding: 20px 15px;
            }
            .header h2 {
                font-size: 1.5em;
            }
            .tab-content {
                padding: 20px 15px;
            }
        }

        /* ===== SECTION HEADERS ===== */
        .section-header {
            grid-column: 1 / -1;
            margin: 15px 0 10px 0;
            padding-bottom: 8px;
            border-bottom: 2px solid #e0e7ff;
            color: #1e3c72;
            font-size: 1.3em;
            font-weight: 600;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .section-header i {
            background: #1976d2;
            color: white;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 12px;
            font-style: normal;
        }

        /* ===== FORM FIELD STYLES ===== */
        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            font-weight: 600;
            color: #1e3c72;
            margin-bottom: 6px;
            font-size: 0.9em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .form-group label i {
            color: #1976d2;
            margin-right: 6px;
            font-style: normal;
        }

        .form-control {
            padding: 10px 14px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 0.95em;
            transition: all 0.3s ease;
            background: white;
            width: 100%;
            outline: none;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        .form-control:hover {
            border-color: #003366;
        }

        select.form-control {
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231976d2' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 12px center;
            background-size: 14px;
        }

        .form-control[readonly] {
            background-color: #f5f5f5;
            cursor: not-allowed;
        }

        .full-width {
            grid-column: 1 / -1;
        }

        /* ===== VALIDATION STYLES - IMPROVED ===== */
        .validation-summary {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
        }
        
        .validation-summary ul {
            margin-left: 20px;
            margin-bottom: 0;
        }
        
        .field-validation-error {
            color: #dc3545;
            font-size: 0.75em;
            margin-top: 4px;
            display: block;
        }
        
        /* Show validation errors inline */
        .form-group .field-validation-error {
            margin-top: 5px;
        }

        /* ===== DEPARTMENTS SECTION - ADAPTIVE ===== */
        .departments-section {
            grid-column: 1 / -1;
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
            overflow-x: auto;
        }

        .departments-title {
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .departments-title i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }

        .departments-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(180px, 1fr));
            gap: 12px;
        }
        
        .departments-grid table {
            width: 100%;
        }
        
        .departments-grid td {
            padding: 5px 0;
        }
        
        .departments-grid input[type="checkbox"] {
            margin-right: 8px;
            transform: scale(1.1);
        }

        .select-all-btn {
            background: white;
            border: 2px solid #1976d2;
            color: #1976d2;
            padding: 6px 16px;
            border-radius: 30px;
            font-size: 0.85em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-bottom: 12px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .select-all-btn:hover {
            background: #1976d2;
            color: white;
        }

        .selected-count {
            display: inline-block;
            background: #1976d2;
            color: white;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 0.8em;
            font-weight: 600;
            margin-left: 10px;
        }

        /* ===== ELIGIBILITY CRITERIA SECTION ===== */
        .eligibility-section {
            grid-column: 1 / -1;
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
        }

        .eligibility-title {
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .eligibility-title i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }

        .eligibility-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }

        /* ===== FILE UPLOAD SECTION ===== */
        .file-upload-section {
            grid-column: 1 / -1;
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
        }

        .file-upload-title {
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .file-upload-title i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }

        .file-input {
            padding: 8px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            width: 100%;
        }

        /* ===== ROUNDS SECTION ===== */
        .rounds-container {
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
            overflow-x: hidden;
        }

        .rounds-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
            flex-wrap: wrap;
            gap: 10px;
        }

        .rounds-title {
            font-weight: 700;
            color: #1e3c72;
            font-size: 1.1em;
            display: flex;
            align-items: center;
        }

        .rounds-title i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }

        .add-round-panel {
            background: white;
            padding: 15px;
            border-radius: 12px;
            border: 2px dashed #1976d2;
            margin-bottom: 15px;
            display: flex;
            gap: 10px;
            align-items: center;
            flex-wrap: wrap;
        }

        .add-round-input {
            flex: 1;
            min-width: 200px;
            padding: 10px 14px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 0.95em;
            transition: all 0.3s ease;
        }

        .add-round-input:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
            outline: none;
        }

        .btn-add-round {
            background: linear-gradient(135deg, #28a745 0%, #34ce57 100%);
            color: white;
            border: none;
            border-radius: 12px;
            padding: 10px 20px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
        }

        .btn-add-round:hover {
            background: linear-gradient(135deg, #218838 0%, #28a745 100%);
            transform: translateY(-2px);
        }

        .rounds-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 12px;
            margin-top: 15px;
        }

        .round-item-card {
            background: white;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            padding: 12px;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: all 0.3s ease;
        }

        .round-item-card:hover {
            border-color: #1976d2;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
        }

        .round-icon {
            width: 36px;
            height: 36px;
            background: #e3f2fd;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.1em;
            color: #1976d2;
        }

        .round-details {
            flex: 1;
        }

        .round-name {
            font-weight: 700;
            color: #1e3c72;
            font-size: 0.95em;
            word-wrap: break-word;
        }

        .btn-remove-round {
            background: none;
            border: none;
            color: #dc3545;
            font-size: 1.1em;
            cursor: pointer;
            padding: 5px 8px;
            border-radius: 8px;
            transition: all 0.3s ease;
            opacity: 0.6;
        }

        .btn-remove-round:hover {
            opacity: 1;
            background: #fee;
        }

        .no-rounds-message {
            grid-column: 1 / -1;
            text-align: center;
            padding: 30px;
            background: white;
            border-radius: 12px;
            border: 2px dashed #e0e7ff;
            color: #6c757d;
        }

        /* ===== BUTTON STYLES ===== */
        .btn {
            padding: 10px 24px;
            border: none;
            border-radius: 50px;
            font-size: 0.95em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 130px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .btn-secondary {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 10px 24px;
            border-radius: 50px;
            font-size: 0.95em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 130px;
        }

        .btn-secondary:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .btn-danger {
            background: white;
            color: #dc3545;
            border: 2px solid #dc3545;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 0.85em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .btn-danger:hover {
            background: #dc3545;
            color: white;
        }

        .btn-warning {
            background: white;
            color: #ffc107;
            border: 2px solid #ffc107;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 0.85em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-right: 5px;
        }

        .btn-warning:hover {
            background: #ffc107;
            color: white;
        }

        .btn-back {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 6px 16px;
            border-radius: 30px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 0.85em;
        }

        .btn-back:hover {
            background: #e3f2fd;
            transform: translateX(-3px);
        }

        .btn-save-all {
            background: linear-gradient(135deg, #28a745 0%, #34ce57 100%);
            color: white;
            border: none;
            padding: 10px 24px;
            border-radius: 30px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .btn-save-all:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(40, 167, 69, 0.3);
        }

        .button-section {
            margin-top: 25px;
            display: flex;
            gap: 15px;
            align-items: center;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        /* ===== DRIVE LIST SECTION ===== */
        .drive-list-section {
            background: #f5f9ff;
            padding: 20px;
            border-radius: 15px;
            margin-top: 25px;
            border: 2px solid #e0e7ff;
            overflow-x: auto;
        }

        .drive-list-section h3 {
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .drive-list-section h3 i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
        }

        .drive-grid {
            overflow-x: auto;
        }

        .drive-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 600px;
        }

        .drive-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 10px 8px;
            font-weight: 600;
            text-align: center;
        }

        .drive-table td {
            padding: 10px 8px;
            border-bottom: 1px solid #e0e7ff;
            text-align: center;
        }

        .drive-table tr:hover {
            background: #f5f9ff;
        }

        .grid-pager {
            padding: 10px;
            background: #f5f9ff;
            text-align: center;
        }

        /* ===== STUDENT SELECTION TABLES ===== */
        .student-table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            margin-top: 15px;
        }

        .student-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 600px;
        }

        .student-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px 10px;
            font-weight: 600;
            text-align: left;
        }

        .student-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
        }

        .student-table tr:hover {
            background: #f5f9ff;
        }

        /* ===== DATE PICKER ===== */
        .date-picker {
            display: flex;
            gap: 8px;
        }

        .calendar-button {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            border-radius: 12px;
            padding: 0 16px;
            cursor: pointer;
            font-size: 1.1em;
            transition: all 0.3s ease;
            white-space: nowrap;
        }

        .calendar-button:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        /* ===== DIALOG ===== */
        .dialog-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 9999;
            justify-content: center;
            align-items: center;
        }

        .dialog-box {
            background: white;
            border-radius: 15px;
            width: 90%;
            max-width: 380px;
            padding: 20px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .dialog-icon {
            font-size: 3em;
            margin-bottom: 10px;
        }

        .dialog-title {
            font-size: 1.3em;
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 8px;
        }

        .dialog-message {
            margin-bottom: 15px;
            color: #666;
        }

        .dialog-buttons {
            display: flex;
            gap: 10px;
            justify-content: center;
        }

        .dialog-btn {
            padding: 8px 25px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            min-width: 100px;
        }

        .dialog-btn-success {
            background: #28a745;
            color: white;
        }

        .dialog-btn-error {
            background: #dc3545;
            color: white;
        }

        /* ===== HELPER CLASSES ===== */
        .required::after {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }

        .hint {
            font-size: 0.75em;
            color: #6c757d;
            margin-top: 4px;
        }

        .select-all-container {
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 8px 12px;
            background: #f5f9ff;
            border-radius: 10px;
            flex-wrap: wrap;
        }

        .select-all-container label {
            display: flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
            font-weight: 600;
            color: #1e3c72;
        }

        /* ===== DRIVE INFO CARD ===== */
        .drive-selector {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 20px;
            border-radius: 15px;
            margin-bottom: 25px;
            border: 2px solid #e0e7ff;
        }

        .drive-info-card {
            background: white;
            padding: 15px;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            margin-top: 15px;
        }

        .info-row {
            display: flex;
            margin-bottom: 8px;
            padding: 6px;
            border-bottom: 1px solid #f0f0f0;
            flex-wrap: wrap;
        }

        .info-label {
            font-weight: 600;
            color: #1e3c72;
            width: 120px;
        }

        .info-value {
            color: #333;
            flex: 1;
            word-wrap: break-word;
        }

        /* ===== ROUND PROGRESS ===== */
        .round-progress {
            background: #f5f9ff;
            padding: 15px;
            border-radius: 12px;
            margin-bottom: 20px;
            border: 2px solid #e0e7ff;
        }
        
        .round-progress-step {
            display: inline-block;
            padding: 8px 16px;
            margin: 0 5px;
            border-radius: 30px;
            background: #e0e7ff;
            color: #666;
            font-size: 0.85em;
        }
        
        .round-progress-step.active {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }
        
        .round-progress-step.completed {
            background: #28a745;
            color: white;
        }
        
        .selection-table-container {
            max-height: 400px;
            overflow-y: auto;
            margin-top: 15px;
        }
        
        .selected-students-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .selected-students-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 10px;
            text-align: left;
            position: sticky;
            top: 0;
        }
        
        .selected-students-table td {
            padding: 8px 10px;
            border-bottom: 1px solid #e0e7ff;
        }
        
        .round-summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 15px;
            margin-top: 15px;
        }

        .round-summary-item {
            background: white;
            padding: 15px;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            text-align: center;
            transition: all 0.3s ease;
        }

        .round-summary-item:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
            border-color: #1976d2;
        }

        .round-summary-name {
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 8px;
            font-size: 1em;
        }

        .round-summary-value {
            font-size: 1.5em;
            font-weight: 700;
            color: #1976d2;
            margin: 8px 0;
        }

        .view-students-btn {
            background: #1976d2;
            color: white;
            border: none;
            padding: 8px 12px;
            border-radius: 30px;
            font-size: 0.85em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            width: 100%;
        }

        .view-students-btn:hover {
            background: #1565c0;
            transform: translateY(-2px);
        }

        /* ===== FILTER BUTTONS STYLES ===== */
        .filter-buttons-container {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 20px;
            padding: 12px;
            background: white;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
        }

        .filter-btn {
            padding: 8px 20px;
            border: 2px solid #1976d2;
            background: white;
            color: #1976d2;
            border-radius: 30px;
            font-weight: 600;
            font-size: 0.9em;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .filter-btn:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .filter-btn.active {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border-color: #003366;
        }

        .filter-btn.placed {
            border-color: #28a745;
            color: #28a745;
        }

        .filter-btn.placed.active {
            background: linear-gradient(135deg, #1e7e34 0%, #28a745 100%);
            color: white;
            border-color: #1e7e34;
        }

        .filter-badge {
            display: inline-block;
            background: #1976d2;
            color: white;
            border-radius: 20px;
            padding: 2px 8px;
            font-size: 0.75em;
            margin-left: 8px;
        }

        .filter-badge.placed {
            background: #28a745;
        }

        @media screen and (max-width: 480px) {
            .tab-btn {
                padding: 8px 16px;
                font-size: 0.85em;
            }
            
            .btn, .btn-secondary {
                padding: 8px 18px;
                min-width: 100px;
                font-size: 0.85em;
            }
            
            .info-label {
                width: 100px;
            }
            
            .section-header {
                font-size: 1.1em;
            }
            
            .filter-btn {
                padding: 6px 14px;
                font-size: 0.8em;
            }
        }
    </style>
    <script type="text/javascript">
        function showCalendar(textBoxId) {
            var textBox = document.getElementById(textBoxId);
            if (!textBox) {
                alert('Date field not found');
                return;
            }
            var dateStr = prompt("Enter date (DD-MMM-YYYY format, e.g., 15-Jan-2024):", textBox.value);
            if (dateStr != null && dateStr != "") {
                textBox.value = dateStr;
            }
        }

        function selectAllDepartments() {
            var deptContainer = document.querySelector('.departments-grid');
            if (!deptContainer) return;
            
            var checkboxes = deptContainer.querySelectorAll('input[type="checkbox"]');
            if (checkboxes.length === 0) return;
            
            var allChecked = true;
            for (var i = 0; i < checkboxes.length; i++) {
                if (!checkboxes[i].checked) {
                    allChecked = false;
                    break;
                }
            }
            
            for (var i = 0; i < checkboxes.length; i++) {
                checkboxes[i].checked = !allChecked;
            }
            
            updateSelectedCount();
        }

        function updateSelectedCount() {
            var count = 0;
            var deptContainer = document.querySelector('.departments-grid');
            if (deptContainer) {
                var checkboxes = deptContainer.querySelectorAll('input[type="checkbox"]');
                for (var i = 0; i < checkboxes.length; i++) {
                    if (checkboxes[i].checked) count++;
                }
            }
            var countSpan = document.getElementById('selectedDeptCount');
            if (countSpan) {
                countSpan.innerHTML = count + ' department(s) selected';
            }
        }

        function switchTab(tabName) {
            var tabAddDrive = document.getElementById('tabAddDrive');
            var tabUpdateSelection = document.getElementById('tabUpdateSelection');
            var tabAddDriveContent = document.getElementById('tabAddDriveContent');
            var tabUpdateSelectionContent = document.getElementById('tabUpdateSelectionContent');
            
            if (!tabAddDrive || !tabUpdateSelection || !tabAddDriveContent || !tabUpdateSelectionContent) {
                return;
            }
            
            tabAddDrive.classList.remove('active');
            tabUpdateSelection.classList.remove('active');
            tabAddDriveContent.classList.remove('active');
            tabUpdateSelectionContent.classList.remove('active');
            
            if (tabName === 'add') {
                tabAddDrive.classList.add('active');
                tabAddDriveContent.classList.add('active');
            } else {
                tabUpdateSelection.classList.add('active');
                tabUpdateSelectionContent.classList.add('active');
            }
            
            var hfActiveTab = document.getElementById('<%= hfActiveTab.ClientID %>');
            if (hfActiveTab) {
                hfActiveTab.value = tabName;
            }
        }

        function showSuccessDialog(message) {
            var dialog = document.getElementById('simpleDialog');
            var icon = document.getElementById('dialogIcon');
            var title = document.getElementById('dialogTitle');
            var msg = document.getElementById('dialogMessage');
            var okBtn = document.getElementById('dialogOkBtn');
            
            if (!dialog) return;
            
            icon.innerHTML = '✅';
            title.innerHTML = 'Success!';
            msg.innerHTML = message || 'Operation completed successfully!';
            if (okBtn) okBtn.className = 'dialog-btn dialog-btn-success';
            dialog.style.display = 'flex';
        }

        function showErrorDialog(message) {
            var dialog = document.getElementById('simpleDialog');
            var icon = document.getElementById('dialogIcon');
            var title = document.getElementById('dialogTitle');
            var msg = document.getElementById('dialogMessage');
            var okBtn = document.getElementById('dialogOkBtn');
            
            if (!dialog) return;
            
            icon.innerHTML = '❌';
            title.innerHTML = 'Error!';
            msg.innerHTML = message || 'An error occurred!';
            if (okBtn) okBtn.className = 'dialog-btn dialog-btn-error';
            dialog.style.display = 'flex';
        }

        function hideDialog() {
            var dialog = document.getElementById('simpleDialog');
            if (dialog) {
                dialog.style.display = 'none';
            }
        }

        function confirmReset() {
            return confirm('Are you sure you want to reset the form? All entered data will be lost.');
        }

        function validateRoundInput() {
            var txtNewRound = document.getElementById('<%= txtNewRound.ClientID %>');
            if (!txtNewRound) {
                txtNewRound = document.getElementById('txtNewRound');
            }
            if (!txtNewRound) {
                alert('Error: Round input field not found.');
                return false;
            }
            if (txtNewRound.value.trim() === '') {
                alert('Please enter a round name');
                txtNewRound.focus();
                return false;
            }
            return true;
        }

        function toggleAllCheckboxes(selectAllCheckbox) {
            var checkboxes = document.querySelectorAll('.student-table input[type="checkbox"]');
            for (var i = 0; i < checkboxes.length; i++) {
                checkboxes[i].checked = selectAllCheckbox.checked;
            }
            updateStudentCount();
        }

        function updateStudentCount() {
            var checkboxes = document.querySelectorAll('.student-table input[type="checkbox"]');
            var count = 0;
            for (var i = 0; i < checkboxes.length; i++) {
                if (checkboxes[i].checked) count++;
            }
            var countSpan = document.getElementById('selectedCount');
            if (countSpan) {
                countSpan.innerHTML = count + ' selected';
            }
        }

        function confirmDelete() {
            return confirm('Are you sure you want to delete this drive? This action cannot be undone.');
        }

        function validateDepartments(source, args) {
            var deptContainer = document.querySelector('.departments-grid');
            if (!deptContainer) {
                args.IsValid = false;
                return;
            }
            var checkboxes = deptContainer.querySelectorAll('input[type="checkbox"]');
            var isChecked = false;
            for (var i = 0; i < checkboxes.length; i++) {
                if (checkboxes[i].checked) {
                    isChecked = true;
                    break;
                }
            }
            args.IsValid = isChecked;
        }

        function setStudentFilter(filter) {
            var filterButtons = document.querySelectorAll('.filter-btn');
            filterButtons.forEach(function(btn) {
                btn.classList.remove('active');
            });
            
            var activeBtn = document.getElementById('filterBtn' + filter.charAt(0).toUpperCase() + filter.slice(1));
            if (activeBtn) {
                activeBtn.classList.add('active');
            }
            
            var hfFilter = document.getElementById('<%= hfStudentFilter.ClientID %>');
            if (hfFilter) {
                hfFilter.value = filter;
                __doPostBack('<%= btnApplyFilter.UniqueID %>', '');
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            updateSelectedCount();
        });
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Simple Dialog Box -->
    <div id="simpleDialog" class="dialog-overlay">
        <div class="dialog-box">
            <div class="dialog-icon" id="dialogIcon">✅</div>
            <div class="dialog-title" id="dialogTitle">Success</div>
            <div class="dialog-message" id="dialogMessage">Operation completed successfully!</div>
            <div class="dialog-buttons">
                <button type="button" class="dialog-btn dialog-btn-success" id="dialogOkBtn" onclick="hideDialog()">OK</button>
            </div>
        </div>
    </div>

    <div class="container">
        <div class="header">
            <h2>Placement Drive Management</h2>
            <p>Add new drives and manage student selections</p>
        </div>

        <!-- Tab Navigation -->
        <div class="tab-container">
            <div class="tab-buttons">
                <button type="button" id="tabAddDrive" class="tab-btn active" onclick="switchTab('add')">➕ Add New Drive</button>
                <button type="button" id="tabUpdateSelection" class="tab-btn" onclick="switchTab('update')">📊 Manage Selections</button>
            </div>
        </div>

        <div class="form-body">
            <!-- Validation Summary -->
            <asp:ValidationSummary ID="vsAddDrive" runat="server" CssClass="validation-summary" 
                ValidationGroup="AddDrive" ShowSummary="true" DisplayMode="BulletList" 
                HeaderText="<strong>Please correct the following errors:</strong>" />

            <!-- Message Panel -->
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- ===== TAB 1: ADD DRIVE ===== -->
            <div id="tabAddDriveContent" class="tab-content active">
                <div class="form-grid">
                    <div class="form-group">
                        <label><i>🏢</i> <span class="required">Company</span></label>
                        <asp:DropDownList ID="ddlCompany" runat="server" CssClass="form-control" 
                            AutoPostBack="true" OnSelectedIndexChanged="ddlCompany_SelectedIndexChanged">
                            <asp:ListItem Text="-- Select Company --" Value=""></asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCompany" runat="server" 
                            ControlToValidate="ddlCompany" ErrorMessage="Please select a company"
                            ValidationGroup="AddDrive" SetFocusOnError="true" InitialValue=""
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label><i>📛</i> Company Name</label>
                        <asp:TextBox ID="txtCompanyName" runat="server" CssClass="form-control" 
                            ReadOnly="true" placeholder="Auto-filled from selection"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label><i>📊</i> Sector</label>
                        <asp:TextBox ID="txtSector" runat="server" CssClass="form-control" 
                            ReadOnly="true" placeholder="Auto-filled from selection"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label><i>💰</i> <span class="required">Package (LPA)</span></label>
                        <asp:TextBox ID="txtPackage" runat="server" CssClass="form-control" 
                            placeholder="e.g., 5.5" MaxLength="10"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvPackage" runat="server" 
                            ControlToValidate="txtPackage" ErrorMessage="Package amount is required"
                            ValidationGroup="AddDrive" SetFocusOnError="true"
                            CssClass="field-validation-error" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revPackage" runat="server" 
                            ControlToValidate="txtPackage" ErrorMessage="Please enter a valid package amount (e.g., 5.5)"
                            ValidationExpression="^\d+(\.\d{1,2})?$" ValidationGroup="AddDrive"
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label><i>🎓</i> <span class="required">Course</span></label>
                        <asp:DropDownList ID="ddlCourse" runat="server" CssClass="form-control">
                            <asp:ListItem Text="-- Select Course --" Value=""></asp:ListItem>
                            <asp:ListItem Text="UG" Value="UG"></asp:ListItem>
                            <asp:ListItem Text="PG" Value="PG"></asp:ListItem>
                            <asp:ListItem Text="Both" Value="Both"></asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCourse" runat="server" 
                            ControlToValidate="ddlCourse" ErrorMessage="Please select a course"
                            ValidationGroup="AddDrive" SetFocusOnError="true" InitialValue=""
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label><i>👥</i> <span class="required">Gender</span></label>
                        <asp:DropDownList ID="ddlGender" runat="server" CssClass="form-control">
                            <asp:ListItem Text="-- Select Gender --" Value=""></asp:ListItem>
                            <asp:ListItem Text="Male" Value="Male"></asp:ListItem>
                            <asp:ListItem Text="Female" Value="Female"></asp:ListItem>
                            <asp:ListItem Text="Both" Value="Both"></asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvGender" runat="server" 
                            ControlToValidate="ddlGender" ErrorMessage="Please select gender eligibility"
                            ValidationGroup="AddDrive" SetFocusOnError="true" InitialValue=""
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label><i>📅</i> <span class="required">Drive Date</span></label>
                        <div class="date-picker">
                            <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" 
                                placeholder="DD-MMM-YYYY"></asp:TextBox>
                            <button type="button" class="calendar-button" onclick="showCalendar('<%= txtDate.ClientID %>')">📅</button>
                        </div>
                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" 
                            ControlToValidate="txtDate" ErrorMessage="Drive date is required"
                            ValidationGroup="AddDrive" SetFocusOnError="true"
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>

                    <div class="form-group">
                        <label><i>📍</i> <span class="required">Location</span></label>
                        <asp:TextBox ID="txtLocation" runat="server" CssClass="form-control" 
                            placeholder="Enter drive location" MaxLength="50"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvLocation" runat="server" 
                            ControlToValidate="txtLocation" ErrorMessage="Drive location is required"
                            ValidationGroup="AddDrive" SetFocusOnError="true"
                            CssClass="field-validation-error" Display="Dynamic" />
                    </div>
                </div>

                <!-- Eligible Departments Section -->
                <div class="departments-section">
                    <div class="departments-title">
                        <i>🏛️</i> <span class="required">Eligible Departments</span>
                    </div>
                    
                    <button type="button" class="select-all-btn" onclick="selectAllDepartments()">
                        <span>🔄</span> Select All / Deselect All
                    </button>
                    
                    <div class="departments-grid">
                        <asp:CheckBoxList ID="cblDepartments" runat="server" RepeatDirection="Vertical" 
                            RepeatLayout="Table">
                            <asp:ListItem Text="Computer Science" Value="Computer Science"></asp:ListItem>
                            <asp:ListItem Text="Biochemistry" Value="Biochemistry"></asp:ListItem>
                            <asp:ListItem Text="Microbiology" Value="Microbiology"></asp:ListItem>
                            <asp:ListItem Text="English" Value="English"></asp:ListItem>
                            <asp:ListItem Text="Commerce(PA)" Value="Commerce(PA)"></asp:ListItem>
                        </asp:CheckBoxList>
                    </div>
                    <asp:CustomValidator ID="cvDepartments" runat="server" 
                        ErrorMessage="Please select at least one eligible department"
                        ClientValidationFunction="validateDepartments" 
                        ValidationGroup="AddDrive"
                        CssClass="field-validation-error" Display="Dynamic"
                        OnServerValidate="cvDepartments_ServerValidate"></asp:CustomValidator>
                </div>

                <!-- Eligibility Criteria Section -->
                <div class="eligibility-section">
                    <div class="eligibility-title">
                        <i>✅</i> Eligibility Criteria
                    </div>
                    <div class="eligibility-grid">
                        <div class="form-group">
                            <label><i>📊</i> Minimum CGPA</label>
                            <asp:TextBox ID="txtMinCGPA" runat="server" CssClass="form-control" 
                                placeholder="e.g., 6.5" MaxLength="5"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label><i>📖</i> Minimum Percentage</label>
                            <asp:TextBox ID="txtMinPercentage" runat="server" CssClass="form-control" 
                                placeholder="e.g., 60" MaxLength="5"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label><i>📅</i> Backlogs Allowed</label>
                            <asp:DropDownList ID="ddlBacklogsAllowed" runat="server" CssClass="form-control">
                                <asp:ListItem Text="0" Value="0"></asp:ListItem>
                                <asp:ListItem Text="1" Value="1"></asp:ListItem>
                                <asp:ListItem Text="2" Value="2"></asp:ListItem>
                                <asp:ListItem Text="3" Value="3"></asp:ListItem>
                                <asp:ListItem Text="No Limit" Value="99"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label><i>🎯</i> Passout Year</label>
                            <asp:TextBox ID="txtPassoutYear" runat="server" CssClass="form-control" 
                                placeholder="e.g., 2024" MaxLength="4"></asp:TextBox>
                            <asp:RegularExpressionValidator ID="revPassoutYear" runat="server" 
                                ControlToValidate="txtPassoutYear" ErrorMessage="Please enter a valid 4-digit year (e.g., 2024)"
                                ValidationExpression="^\d{4}$" ValidationGroup="AddDrive"
                                CssClass="field-validation-error" Display="Dynamic" />
                        </div>
                    </div>
                </div>

                <!-- File Upload Section for Job Description -->
                <div class="file-upload-section">
                    <div class="file-upload-title">
                        <i>📄</i> Job Description
                    </div>
                    <div class="form-group">
                        <label><i>📎</i> Upload JD (PDF/DOC)</label>
                        <asp:FileUpload ID="fuJobDescription" runat="server" CssClass="file-input" />
                    </div>
                </div>

                <!-- Dynamic Rounds Section -->
                <div class="rounds-container">
                    <div class="rounds-header">
                        <div class="rounds-title">
                            <i>🔄</i> <span class="required">Selection Rounds</span>
                        </div>
                    </div>

                    <div class="add-round-panel">
                        <asp:TextBox ID="txtNewRound" runat="server" CssClass="add-round-input" 
                            placeholder="Enter round name (e.g., Aptitude Test, Technical Interview, etc.)"></asp:TextBox>
                        <asp:Button ID="btnAddRound" runat="server" Text="➕ Add Round" 
                            CssClass="btn-add-round" OnClick="btnAddRound_Click" OnClientClick="return validateRoundInput();" CausesValidation="false" />
                    </div>

                    <asp:Panel ID="pnlRounds" runat="server">
                        <div class="rounds-list">
                            <asp:Repeater ID="rptRounds" runat="server" OnItemCommand="rptRounds_ItemCommand">
                                <ItemTemplate>
                                    <div class="round-item-card">
                                        <div class="round-icon">🔄</div>
                                        <div class="round-details">
                                            <div class="round-name">
                                                <%# Eval("RoundName") %>
                                                <asp:HiddenField ID="hfTempRoundId" runat="server" Value='<%# Eval("TempId") %>' />
                                            </div>
                                        </div>
                                        <asp:LinkButton ID="btnRemoveRound" runat="server" 
                                            CommandName="RemoveRound" 
                                            CommandArgument='<%# Eval("TempId") %>'
                                            CssClass="btn-remove-round" 
                                            OnClientClick="return confirm('Are you sure you want to remove this round?');"
                                            CausesValidation="false">
                                            ✖
                                        </asp:LinkButton>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>

                        <asp:Panel ID="pnlNoRounds" runat="server" CssClass="no-rounds-message" Visible="false">
                            <i>🔄</i>
                            <h3>No Rounds Added Yet</h3>
                            <p>Use the "Add Round" button above to add selection rounds for this drive.</p>
                        </asp:Panel>
                    </asp:Panel>
                    <asp:CustomValidator ID="cvRounds" runat="server" 
                        ErrorMessage="Please add at least one selection round for this drive"
                        OnServerValidate="cvRounds_ServerValidate" 
                        ValidationGroup="AddDrive"
                        CssClass="field-validation-error" Display="Dynamic"></asp:CustomValidator>
                </div>

                <!-- Button Section -->
                <div class="button-section">
                    <asp:Button ID="btnSaveDrive" runat="server" Text="Add Drive" 
                        CssClass="btn btn-primary" OnClick="btnSaveDrive_Click" 
                        ValidationGroup="AddDrive" />
                    <asp:Button ID="btnReset" runat="server" Text="Reset Form" CssClass="btn-secondary" 
                        OnClick="btnReset_Click" OnClientClick="return confirmReset();" CausesValidation="false" />
                </div>
                
                <!-- All Drives List Section -->
                <div class="drive-list-section" id="divAllDrives" runat="server">
                    <h3><i>📋</i> All Placement Drives</h3>
                    <div class="drive-grid">
                        <asp:GridView ID="gvAllDrives" runat="server" AutoGenerateColumns="false" 
                            CssClass="drive-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                            EmptyDataText="No drives added yet" AllowPaging="true" PageSize="10"
                            OnPageIndexChanging="gvAllDrives_PageIndexChanging" OnRowCommand="gvAllDrives_RowCommand"
                            DataKeyNames="DriveId">
                            <Columns>
                                <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                                <asp:BoundField DataField="Course" HeaderText="Course" />
                                <asp:BoundField DataField="Gender" HeaderText="Gender" />
                                <asp:BoundField DataField="Date" HeaderText="Drive Date" />
                                <asp:BoundField DataField="Location" HeaderText="Location" />
                                <asp:BoundField DataField="Package" HeaderText="Package (LPA)" />
                                <asp:BoundField DataField="Applicants" HeaderText="Applicants" />
                                <asp:BoundField DataField="Selected" HeaderText="Selected" />
                                <asp:TemplateField HeaderText="Actions">
                                    <ItemTemplate>
                                        <asp:Button ID="btnEdit" runat="server" Text="✏️ Edit" 
                                            CommandName="EditDrive" CommandArgument='<%# Eval("DriveId") %>'
                                            CssClass="btn-warning" CausesValidation="false" />
                                        <asp:Button ID="btnDelete" runat="server" Text="🗑️ Delete" 
                                            CommandName="DeleteDrive" CommandArgument='<%# Eval("DriveId") %>'
                                            CssClass="btn-danger" OnClientClick="return confirmDelete();" CausesValidation="false" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                            <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <!-- ===== TAB 2: MANAGE SELECTIONS ===== -->
            <div id="tabUpdateSelectionContent" class="tab-content">
                <div class="drive-selector">
                    <div class="section-header" style="margin-top: 0;">
                        <i>🎯</i> Select Drive
                    </div>
                    
                    <div class="form-grid-2">
                        <div class="form-group">
                            <label><i>🏢</i> <span class="required">Company</span></label>
                            <asp:DropDownList ID="ddlSelectCompany" runat="server" CssClass="form-control" 
                                AutoPostBack="true" OnSelectedIndexChanged="ddlSelectCompany_SelectedIndexChanged"
                                EnableViewState="true">
                                <asp:ListItem Text="-- Select Company --" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>

                        <div class="form-group">
                            <label><i>📅</i> <span class="required">Drive</span></label>
                            <asp:DropDownList ID="ddlSelectDrive" runat="server" CssClass="form-control" 
                                AutoPostBack="true" OnSelectedIndexChanged="ddlSelectDrive_SelectedIndexChanged"
                                EnableViewState="true">
                                <asp:ListItem Text="-- Select Drive --" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <asp:Panel ID="pnlDriveInfo" runat="server" CssClass="drive-info-card" Visible="false">
                        <div class="info-row">
                            <span class="info-label">Company:</span>
                            <span class="info-value"><asp:Label ID="lblDriveCompany" runat="server"></asp:Label></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Location:</span>
                            <span class="info-value"><asp:Label ID="lblDriveLocation" runat="server"></asp:Label></span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Package:</span>
                            <span class="info-value"><asp:Label ID="lblDrivePackage" runat="server"></asp:Label> LPA</span>
                        </div>
                    </asp:Panel>
                </div>

                <!-- Round Progress and Student Selection -->
                <asp:Panel ID="pnlRoundSelection" runat="server" Visible="false">
                    <div class="round-progress">
                        <asp:Repeater ID="rptRoundProgress" runat="server">
                            <ItemTemplate>
                                <span class="round-progress-step <%# Eval("Status") %>">
                                    <%# Eval("RoundName") %>
                                </span>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <div class="rounds-container">
                        <div class="rounds-header">
                            <div class="rounds-title">
                                <i>🔄</i> Current Round: <asp:Label ID="lblCurrentRound" runat="server" Font-Bold="true"></asp:Label>
                            </div>
                        </div>

                        <!-- Student Selection Table -->
                        <div class="student-table-container">
                            <div class="select-all-container">
                                <label>
                                    <input type="checkbox" id="chkSelectAll" onclick="toggleAllCheckboxes(this)" />
                                    <strong>Select All Students</strong>
                                </label>
                                <span class="selected-count" id="selectedCount">0 selected</span>
                            </div>
                            
                            <asp:GridView ID="gvStudentsForSelection" runat="server" AutoGenerateColumns="false" 
                                CssClass="student-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                                EmptyDataText="No eligible students found for this round" 
                                DataKeyNames="StudentId"
                                OnRowDataBound="gvStudentsForSelection_RowDataBound">
                                <Columns>
                                    <asp:TemplateField HeaderText="Select">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkSelect" runat="server" />
                                            <asp:HiddenField ID="hfStudentId" runat="server" Value='<%# Eval("StudentId") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                                    <asp:BoundField DataField="StudentName" HeaderText="Student Name" />
                                    <asp:BoundField DataField="Department" HeaderText="Department" />
                                    <asp:BoundField DataField="Semester" HeaderText="Semester" />
                                    <asp:BoundField DataField="CGPA" HeaderText="CGPA" />
                                    <asp:TemplateField HeaderText="Previously Selected">
                                        <ItemTemplate>
                                            <asp:Label ID="lblPreviousSelections" runat="server" Text='<%# Eval("PreviousSelections") %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>

                        <div style="display: flex; justify-content: space-between; margin-top: 20px;">
                            <asp:Button ID="btnPreviousRound" runat="server" Text="← Previous Round" 
                                CssClass="btn-back" OnClick="btnPreviousRound_Click" Visible="false" CausesValidation="false" />
                            <div>
                                <asp:Button ID="btnSaveCurrentRound" runat="server" Text="💾 Save Round Selections" 
                                    CssClass="btn-save-all" OnClick="btnSaveCurrentRound_Click" CausesValidation="false" />
                                <asp:Button ID="btnNextRound" runat="server" Text="Next Round →" 
                                    CssClass="btn-primary" OnClick="btnNextRound_Click" Visible="false" CausesValidation="false" />
                            </div>
                        </div>
                    </div>
                </asp:Panel>

                <!-- Student Selection Summary with Filters -->
                <div class="drive-list-section">
                    <h3><i>📊</i> Student Selection Summary</h3>
                    
                    <!-- Filter Buttons -->
                    <div class="filter-buttons-container">
                        <button type="button" id="filterBtnAll" class="filter-btn active" onclick="setStudentFilter('all')">
                            📋 All Students <span class="filter-badge" id="allCount">0</span>
                        </button>
                        <button type="button" id="filterBtnRound1" class="filter-btn" onclick="setStudentFilter('round1')">
                            🔵 Round 1 Selected <span class="filter-badge" id="round1Count">0</span>
                        </button>
                        <button type="button" id="filterBtnRound2" class="filter-btn" onclick="setStudentFilter('round2')">
                            🟢 Round 2 Selected <span class="filter-badge" id="round2Count">0</span>
                        </button>
                        <button type="button" id="filterBtnRound3" class="filter-btn" onclick="setStudentFilter('round3')">
                            🟠 Round 3 Selected <span class="filter-badge" id="round3Count">0</span>
                        </button>
                        <button type="button" id="filterBtnPlaced" class="filter-btn placed" onclick="setStudentFilter('placed')">
                            🏆 Placed Students <span class="filter-badge placed" id="placedCount">0</span>
                        </button>
                    </div>
                    
                    <div class="selection-table-container">
                        <asp:GridView ID="gvSelectedStudents" runat="server" AutoGenerateColumns="false" 
                            CssClass="selected-students-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                            EmptyDataText="No students found for the selected filter" AllowPaging="true" PageSize="15"
                            OnPageIndexChanging="gvSelectedStudents_PageIndexChanging"
                            OnRowDataBound="gvSelectedStudents_RowDataBound">
                            <Columns>
                                <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                                <asp:BoundField DataField="StudentName" HeaderText="Student Name" />
                                <asp:BoundField DataField="Department" HeaderText="Department" />
                                <asp:TemplateField HeaderText="Selected Rounds">
                                    <ItemTemplate>
                                        <asp:Label ID="lblSelectedRounds" runat="server" Text='<%# Eval("SelectedRounds") %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="TotalSelections" HeaderText="Total Rounds" />
                                <asp:BoundField DataField="LatestSelectionDate" HeaderText="Latest Selection" />
                                <asp:TemplateField HeaderText="Status">
                                    <ItemTemplate>
                                        <span class="round-progress-step completed" style="background: #28a745;">
                                            <asp:Label ID="lblPlacementStatus" runat="server" Text='<%# Eval("PlacementStatus") %>'></asp:Label>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                            <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                        </asp:GridView>
                    </div>
                </div>

                <!-- Round-wise Selection Summary -->
                <div class="drive-list-section">
                    <h3><i>🎯</i> Round-wise Selection Summary</h3>
                    <div class="drive-grid">
                        <asp:GridView ID="gvRoundSummary" runat="server" AutoGenerateColumns="false" 
                            CssClass="drive-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                            EmptyDataText="No selections made yet">
                            <Columns>
                                <asp:BoundField DataField="RoundName" HeaderText="Round Name" />
                                <asp:BoundField DataField="RoundOrder" HeaderText="Round Order" />
                                <asp:BoundField DataField="SelectedCount" HeaderText="Students Selected" />
                                <asp:BoundField DataField="SelectionDate" HeaderText="Selection Date" />
                            </Columns>
                            <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                        </asp:GridView>
                    </div>
                </div>

                <!-- Selection History -->
                <div class="drive-list-section">
                    <h3><i>📋</i> Selection History</h3>
                    <div class="drive-grid">
                        <asp:GridView ID="gvSelectionHistory" runat="server" AutoGenerateColumns="false" 
                            CssClass="drive-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                            EmptyDataText="No selection records found" AllowPaging="true" PageSize="5"
                            OnPageIndexChanging="gvSelectionHistory_PageIndexChanging">
                            <Columns>
                                <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                                <asp:BoundField DataField="Date" HeaderText="Drive Date" />
                                <asp:BoundField DataField="Rounds" HeaderText="Rounds" />
                                <asp:BoundField DataField="Selected" HeaderText="Selected" />
                            </Columns>
                            <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                        </asp:GridView>
                    </div>
                </div>
                
            </div>
            <!-- Placement Records Section -->
<div class="drive-list-section">
    <h3><i>🏆</i> Placement Records</h3>
    <div class="drive-grid">
        <asp:GridView ID="gvPlacementRecords" runat="server" AutoGenerateColumns="false" 
            CssClass="drive-table" GridLines="None" ShowHeaderWhenEmpty="true" 
            EmptyDataText="No placement records found" AllowPaging="true" PageSize="10"
            OnPageIndexChanging="gvPlacementRecords_PageIndexChanging">
            <Columns>
                <asp:BoundField DataField="StudentName" HeaderText="Student Name" />
                <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                <asp:BoundField DataField="Department" HeaderText="Department" />
                <asp:BoundField DataField="CompanyName" HeaderText="Company" />
                <asp:BoundField DataField="Package" HeaderText="Package (LPA)" DataFormatString="{0:F2}" />
                <asp:BoundField DataField="PlacementDate" HeaderText="Selected Date" DataFormatString="{0:dd-MMM-yyyy}" />
            </Columns>
            <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
        </asp:GridView>
    </div>
</div>

            <asp:HiddenField ID="hfCompanyId" runat="server" Value="0" />
            <asp:HiddenField ID="hfDriveId" runat="server" Value="0" />
            <asp:HiddenField ID="hfActiveTab" runat="server" Value="add" />
            <asp:HiddenField ID="hfCurrentRoundOrder" runat="server" Value="1" />
            <asp:HiddenField ID="hfCurrentRoundId" runat="server" Value="0" />
            <asp:HiddenField ID="hfCurrentRoundName" runat="server" Value="" />
            <asp:HiddenField ID="hfStudentFilter" runat="server" Value="all" />
            <asp:Button ID="btnApplyFilter" runat="server" OnClick="btnApplyFilter_Click" Style="display: none;" CausesValidation="false" />
        </div>
    </div>
</asp:Content>