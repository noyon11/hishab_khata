<?php
// Hishab Khata - 1-Click cPanel Database Installer
$message = '';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $host = trim($_POST['db_host'] ?? 'localhost');
    $name = trim($_POST['db_name'] ?? '');
    $user = trim($_POST['db_user'] ?? '');
    $pass = $_POST['db_pass'] ?? '';

    if (!$name || !$user) {
        $error = 'Database Name এবং Database Username অবশ্যই দিতে হবে।';
    } else {
        try {
            $dsn = "mysql:host={$host};dbname={$name};charset=utf8mb4";
            $pdo = new PDO($dsn, $user, $pass, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_EMULATE_PREPARES => true,
            ]);

            $sqlFile = __DIR__ . '/database.sql';
            if (!file_exists($sqlFile)) {
                throw new Exception('database.sql ফাইল পাওয়া যায়নি!');
            }
            $sql = file_get_contents($sqlFile);
            $pdo->exec($sql);

            $pdo->prepare("UPDATE hk_users SET password_hash = ? WHERE username = 'bashar'")->execute([password_hash('NoyonJannat@12', PASSWORD_BCRYPT)]);
            $pdo->prepare("UPDATE hk_users SET password_hash = ? WHERE username = 'manager'")->execute([password_hash('manager123', PASSWORD_BCRYPT)]);
            $pdo->prepare("UPDATE hk_users SET password_hash = ? WHERE username = 'staff'")->execute([password_hash('staff123', PASSWORD_BCRYPT)]);

            // Write updated api/config.php
            $configTemplate = file_get_contents(__DIR__ . '/api/config.php');
            $configUpdated = preg_replace(
                [
                    "/define\('DB_HOST',\s*'[^']*'\);/",
                    "/define\('DB_NAME',\s*'[^']*'\);/",
                    "/define\('DB_USER',\s*'[^']*'\);/",
                    "/define\('DB_PASS',\s*'[^']*'\);/",
                ],
                [
                    "define('DB_HOST', " . var_export($host, true) . ");",
                    "define('DB_NAME', " . var_export($name, true) . ");",
                    "define('DB_USER', " . var_export($user, true) . ");",
                    "define('DB_PASS', " . var_export($pass, true) . ");",
                ],
                $configTemplate
            );
            file_put_contents(__DIR__ . '/api/config.php', $configUpdated);

            $message = 'অভিনন্দন! MySQL ডাটাবেজ ইম্পোর্ট এবং config.php কনফিগারেশন সফল হয়েছে। নিরাপত্তার জন্য এখন ফাইল ম্যানেজার থেকে install.php মুছে ফেলুন এবং index.html ওপেন করুন।';
        } catch (Throwable $e) {
            $error = 'ত্রুটি: ' . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="bn">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>হিসাব খাতা - cPanel ইনস্টলার</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #0f172a; color: #f8fafc; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0; padding: 16px; }
    .card { background: #ffffff; color: #0f172a; max-width: 480px; width: 100%; border-radius: 16px; padding: 28px; box-shadow: 0 20px 45px rgba(0,0,0,0.35); }
    h1 { margin: 0 0 6px; font-size: 20px; }
    p { margin: 0 0 20px; font-size: 13px; color: #475569; }
    label { display: block; font-size: 12px; font-weight: 600; margin-bottom: 5px; color: #334155; }
    input { width: 100%; box-sizing: border-box; padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 14px; margin-bottom: 14px; }
    button { width: 100%; padding: 12px; background: #059669; color: #fff; border: 0; border-radius: 8px; font-size: 14px; font-weight: 700; cursor: pointer; }
    button:hover { background: #047857; }
    .ok { padding: 12px; border-radius: 8px; background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; font-size: 13px; margin-bottom: 16px; }
    .err { padding: 12px; border-radius: 8px; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; font-size: 13px; margin-bottom: 16px; }
    .link { display: inline-block; margin-top: 12px; color: #059669; font-weight: 700; text-decoration: none; }
  </style>
</head>
<body>
  <div class="card">
    <h1>হিসাব খাতা · cPanel সেটআপ উইজার্ড</h1>
    <p>আপনার cPanel থেকে তৈরি করা MySQL ডাটাবেজের তথ্য দিন:</p>
    <?php if ($message): ?>
      <div class="ok"><?= htmlspecialchars($message) ?><br><a class="link" href="index.html">ওয়েবসাইটে প্রবেশ করুন →</a></div>
    <?php endif; ?>
    <?php if ($error): ?>
      <div class="err"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>
    <form method="POST">
      <label>MySQL Host (সাধারণত localhost)</label>
      <input type="text" name="db_host" value="<?= htmlspecialchars($_POST['db_host'] ?? 'localhost') ?>" required />
      <label>MySQL Database Name (যেমন: cpaneluser_hishab)</label>
      <input type="text" name="db_name" value="<?= htmlspecialchars($_POST['db_name'] ?? '') ?>" required />
      <label>MySQL Username</label>
      <input type="text" name="db_user" value="<?= htmlspecialchars($_POST['db_user'] ?? '') ?>" required />
      <label>MySQL Password</label>
      <input type="password" name="db_pass" value="" />
      <button type="submit">ডাটাবেজ ইম্পোর্ট ও ইনস্টল করুন</button>
    </form>
  </div>
</body>
</html>
