=============================================================
হিসাব খাতা (Hishab Khata) - cPanel ও XAMPP লাইভ সেটআপ গাইড
Technology: React + Tailwind UI + PHP 8 REST API + MySQL
=============================================================

ধাপ ১: ফাইল আপলোড করুন
- এই সম্পূর্ণ ZIP ফাইলটি cPanel File Manager দিয়ে `public_html/` (অথবা সাবডোমেইন/ফোল্ডার)
  কিংবা লোকাল XAMPP-এর `htdocs/hishab-khata/` ফোল্ডারে Extract করুন।
  (অবশ্যই `.htaccess` ফাইলটিও যেন ওই ফোল্ডারে থাকে তা নিশ্চিত করুন।)

ধাপ ২: MySQL ডাটাবেজ তৈরি করুন
- cPanel -> MySQL® Databases-এ গিয়ে নতুন Database ও Database User (ALL PRIVILEGES সহ) তৈরি করুন।
- লোকাল XAMPP ব্যবহার করলে `http://localhost/phpmyadmin` থেকে নতুন একটি Database (যেমন: hishab_db) তৈরি করুন।

ধাপ ৩: ১-ক্লিক ইনস্টলার চালান (সবচেয়ে সহজ উপায়)
- লাইভ হোস্টিং হলে ব্রাউজারে যান: https://yourdomain.com/install.php
- লোকাল XAMPP হলে ব্রাউজারে যান: http://localhost/hishab-khata/install.php
- MySQL Host (localhost), Database Name, Username (XAMPP হলে root) ও Password দিয়ে
  "ডাটাবেজ ইম্পোর্ট ও ইনস্টল করুন" বাটনে ক্লিক করুন।
- ইনস্টল হয়ে গেলে নিরাপত্তার জন্য `install.php` ফাইলটি ডিলিট করে দিন।

ধাপ ৪: লগইন করুন
- ব্রাউজারে আপনার সাইট ওপেন করুন (যেমন: https://yourdomain.com অথবা http://localhost/hishab-khata/)।
- ডিফল্ট সুপার অ্যাডমিন লগইন:
  - Username: bashar | Password: ******** (প্রথম লগইনের পর প্রোফাইল থেকে পাসওয়ার্ড পরিবর্তন করুন)
