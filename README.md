# How to Change Your URL in Moodle

This guide explains how to change your Moodle site's URL to a new domain or subdomain. This process involves updating both the database and the configuration file.

**⚠️ Important:** Always perform a complete backup of your database and files before proceeding with this operation. This process cannot be easily reverted without a backup.

## Prerequisites

- Access to your Moodle Dashboard (admin account)
- Access to your Moodle installation files (via FTP or File Manager)
- A complete backup of your database and files

## Steps to Change Your Moodle URL

### Step 1: Access the Database Search and Replace Tool

1. Log in to your Moodle Dashboard as an administrator.
2. Navigate to the database search and replace tool by adding one of the following to the end of your Moodle URL:

   - **For newer Moodle versions:** `/admin/tool/replace/index.php`
   - **For older Moodle versions:** `/admin/replace.php`

   Example: `https://example.com/admin/tool/replace/index.php`
3. You will see a warning message stating:

   > "This script is not supported, always make complete backup before proceeding! This operation can not be reverted! Several tables are not updated as part of the text replacement. This include configuration, log, events, and session tables."
   >

### Step 2: Perform Database Search and Replace

1. In the **"Search whole database for"** field, enter your **existing URL**.

   - Example: `https://example.com`
2. In the **"Replace with this string"** field, enter your **new URL**.

   - Example: `https://newdomain.example.com`
3. Check the box for **"Shorten result if necessary"** (optional, but recommended for large databases).
4. Confirm that you understand the risks by checking the box for **"I understand the risks of this operation"**.
5. Click the **"Yes, do it!"** button to proceed.
6. Wait for the process to complete. You will see a message stating "…finished" at the bottom when done.
7. Click the **"Continue"** button to return to the Moodle dashboard.

### Step 3: Update the Configuration File

1. Using FTP or File Manager, navigate to your Moodle installation directory.
2. Open the `config.php` file for editing.
3. Locate the line starting with `$CFG->wwwroot`:

   ```php
   $CFG->wwwroot = 'https://example.com';
   ```
4. Update it to your new URL:

   ```php
   $CFG->wwwroot = 'https://newdomain.example.com';
   ```

I made use of this command in my own case: ```docker exec moodle sed -i "s|https://example.com|https://newdomain.example.com|g" /var/www/html/config.php```

5. **Optional:** If your `dataroot` path contains the old domain name, you may also need to update:

   ```php
   $CFG->dataroot = '/path/to/new/dataroot';
   ```
6. Save your changes.
