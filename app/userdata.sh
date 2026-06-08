#!/bin/bash
# Install Apache and PHP
amazon-linux-extras enable php8.0
yum install -y httpd php php-mysqlnd
systemctl start httpd
systemctl enable httpd

# Create DB Config with injected Terraform variables
cat << 'CONFIG' > /var/www/html/db_config.php
<?php
define('DB_HOST', '${db_host}');
define('DB_USER', '${db_user}');
define('DB_PASS', '${db_pass}');
define('DB_NAME', 'webappdb');
?>
CONFIG

# Create the main PHP Web App
cat << 'PHP_CODE' > /var/www/html/index.php
<?php
require 'db_config.php';

// Attempt DB connection
$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);

$db_status = "Connected (RDS)";
$db_indicator = "var(--success)";
$visitor_count = 0;

if ($conn->connect_error) {
    $db_status = "Connection Failed";
    $db_indicator = "#ef4444"; // Red for failure
} else {
    // 1. Create table if not exists to save data
    $sql = "CREATE TABLE IF NOT EXISTS visitors (
        id INT(6) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        ip_address VARCHAR(50) NOT NULL,
        user_agent TEXT,
        visit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )";
    $conn->query($sql);

    // 2. Insert user data to prove backend works
    $ip = $_SERVER['REMOTE_ADDR'];
    $ua = $_SERVER['HTTP_USER_AGENT'];
    $stmt = $conn->prepare("INSERT INTO visitors (ip_address, user_agent) VALUES (?, ?)");
    $stmt->bind_param("ss", $ip, $ua);
    $stmt->execute();
    $stmt->close();
    
    // 3. Query total count
    $result = $conn->query("SELECT COUNT(*) AS count FROM visitors");
    if ($result) {
        $row = $result->fetch_assoc();
        $visitor_count = $row['count'];
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AWS Cloud Deployment with Backend</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #6366f1; --primary-hover: #4f46e5; --bg-dark: #0f172a; --card-bg: rgba(30, 41, 59, 0.7); --text-main: #f8fafc; --text-muted: #94a3b8; --success: #10b981; }
        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; background: var(--bg-dark); color: var(--text-main); min-height: 100vh; display: flex; flex-direction: column; align-items: center; justify-content: center; background-image: radial-gradient(circle at 15% 50%, rgba(99, 102, 241, 0.15), transparent 25%), radial-gradient(circle at 85% 30%, rgba(16, 185, 129, 0.15), transparent 25%); }
        .container { max-width: 800px; width: 90%; padding: 3rem; background: var(--card-bg); backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px); border-radius: 24px; border: 1px solid rgba(255, 255, 255, 0.1); box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5); text-align: center; animation: fadeUp 1s ease-out; }
        @keyframes fadeUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
        h1 { font-size: 2.8rem; font-weight: 800; margin-bottom: 1rem; background: linear-gradient(135deg, #a5b4fc, #6366f1); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        p { color: var(--text-muted); font-size: 1.125rem; line-height: 1.6; margin-bottom: 2.5rem; }
        .status-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1.5rem; margin-bottom: 2rem; }
        .status-card { background: rgba(15, 23, 42, 0.6); padding: 1.5rem; border-radius: 16px; border: 1px solid rgba(255, 255, 255, 0.05); transition: transform 0.3s ease, box-shadow 0.3s ease; }
        .status-card:hover { transform: translateY(-5px); box-shadow: 0 10px 25px -5px rgba(99, 102, 241, 0.3); border-color: rgba(99, 102, 241, 0.5); }
        .icon { font-size: 2rem; margin-bottom: 1rem; }
        .label { font-size: 0.875rem; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); margin-bottom: 0.5rem; }
        .value { font-weight: 600; font-size: 1.25rem; display: flex; align-items: center; justify-content: center; gap: 0.5rem; }
        .indicator { width: 8px; height: 8px; border-radius: 50%; background: var(--success); box-shadow: 0 0 10px var(--success); animation: pulse 2s infinite; }
        @keyframes pulse { 0% { box-shadow: 0 0 0 0 rgba(16, 185, 129, 0.7); } 70% { box-shadow: 0 0 0 10px rgba(16, 185, 129, 0); } 100% { box-shadow: 0 0 0 0 rgba(16, 185, 129, 0); } }
        .stat-box { background: rgba(99, 102, 241, 0.1); border: 1px solid rgba(99, 102, 241, 0.3); padding: 1rem; border-radius: 12px; margin-bottom: 2rem; color: #a5b4fc; font-weight: 600; font-size: 1.1rem; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Fullstack Cloud App Live</h1>
        <p>Your PHP Application is running on EC2 and is actively reading & writing to the MySQL RDS database in the private subnet!</p>
        
        <div class="stat-box">
            🚀 You are visitor #<?php echo $visitor_count; ?> saved in the database!
        </div>

        <div class="status-grid">
            <div class="status-card">
                <div class="icon">🌐</div>
                <div class="label">Web Server</div>
                <div class="value"><span class="indicator"></span> Active (EC2)</div>
            </div>
            <div class="status-card">
                <div class="icon">🗄️</div>
                <div class="label">Database</div>
                <div class="value">
                    <span class="indicator" style="background: <?php echo $db_indicator; ?>; box-shadow: 0 0 10px <?php echo $db_indicator; ?>;"></span> 
                    <?php echo $db_status; ?>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
PHP_CODE

# Change permissions
chown -R apache:apache /var/www/html/
