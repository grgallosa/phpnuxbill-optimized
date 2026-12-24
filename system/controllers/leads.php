<?php

/**
 *  PHP Mikrotik Billing (https://github.com/hotspotbilling/phpnuxbill/)
 *  by https://t.me/ibnux
 *
 *  Leads / Online Fiber Applications controller.
 *  - Public intake endpoint: ?_route=leads/submit (JSON POST from landing page)
 *  - Admin management: ?_route=leads, leads/view/{id}, leads/status/{id},
 *    leads/convert/{id}, leads/delete/{id}
 **/

function leads_ensure_table(): void
{
    static $checked = false;
    if ($checked) {
        return;
    }
    $checked = true;
    ORM::get_db()->exec("
        CREATE TABLE IF NOT EXISTS `tbl_pending_applications` (
          `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
          `plan_slug` VARCHAR(64) NOT NULL,
          `plan_id` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Mapped server-side to PHPNuxBill tbl_plans.id',
          `full_name` VARCHAR(120) NOT NULL,
          `phone` VARCHAR(20) NOT NULL DEFAULT '',
          `email` VARCHAR(160) NOT NULL DEFAULT '',
          `barangay` VARCHAR(150) NOT NULL,
          `landmark` VARCHAR(200) NOT NULL DEFAULT '',
          `latitude` DECIMAL(9, 6) NOT NULL,
          `longitude` DECIMAL(9, 6) NOT NULL,
          `install_slot` VARCHAR(64) NOT NULL DEFAULT 'Anytime',
          `referral_note` TEXT NULL,
          `status` ENUM('pending', 'surveyed', 'installed', 'rejected') NOT NULL DEFAULT 'pending',
          `ip_address` VARCHAR(45) NOT NULL DEFAULT '0.0.0.0',
          `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
          PRIMARY KEY (`id`),
          INDEX `idx_pending_status_created` (`status`, `created_at`),
          INDEX `idx_pending_ip_created` (`ip_address`, `created_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
}

function leads_plan_catalog(): array
{
    return [
        'fiber-solo' => [
            'plan_id' => 1,
            'name'    => 'Solo',
            'speed'   => '10 Mbps',
            'price'   => 'PHP 799/mo',
            'label'   => 'Solo (10 Mbps — PHP 799/mo)',
        ],
        'fiber-family' => [
            'plan_id' => 2,
            'name'    => 'Family',
            'speed'   => '15 Mbps',
            'price'   => 'PHP 999/mo',
            'label'   => 'Family (15 Mbps — PHP 999/mo)',
        ],
        'fiber-pro' => [
            'plan_id' => 3,
            'name'    => 'Pro',
            'speed'   => '30 Mbps',
            'price'   => 'PHP 1,199/mo',
            'label'   => 'Pro (30 Mbps — PHP 1,199/mo)',
        ],
    ];
}

function leads_json_response(int $statusCode, array $payload): void
{
    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: no-store');
    echo json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

function leads_clean_string($value): string
{
    if (!is_string($value)) {
        return '';
    }
    $stripped = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]+/', '', $value) ?? $value;
    return trim($stripped);
}

function leads_single_line(string $value): string
{
    $flattened = preg_replace('/[\r\n\t]+/', ' ', $value) ?? $value;
    $collapsed = preg_replace('/\s{2,}/', ' ', $flattened) ?? $flattened;
    return trim($collapsed);
}

function leads_client_ip(): string
{
    $remoteAddr = (string)($_SERVER['REMOTE_ADDR'] ?? '');
    $isPrivateProxy = $remoteAddr !== '' && filter_var(
        $remoteAddr,
        FILTER_VALIDATE_IP,
        FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE
    ) === false;

    if ($isPrivateProxy) {
        $xff = (string)($_SERVER['HTTP_X_FORWARDED_FOR'] ?? '');
        if ($xff !== '') {
            $first = trim(explode(',', $xff)[0]);
            if (filter_var($first, FILTER_VALIDATE_IP) !== false) {
                return $first;
            }
        }
    }

    if ($remoteAddr !== '' && filter_var($remoteAddr, FILTER_VALIDATE_IP) !== false) {
        return $remoteAddr;
    }
    return '0.0.0.0';
}

function leads_verify_turnstile(string $token, string $clientIp, string $secretKey): bool
{
    if ($token === '' || strlen($token) > 2048) {
        return false;
    }
    $ch = curl_init('https://challenges.cloudflare.com/turnstile/v0/siteverify');
    if ($ch === false) {
        return false;
    }
    curl_setopt_array($ch, [
        CURLOPT_POST           => true,
        CURLOPT_POSTFIELDS     => http_build_query([
            'secret'   => $secretKey,
            'response' => $token,
            'remoteip' => $clientIp,
        ]),
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 8,
        CURLOPT_CONNECTTIMEOUT => 4,
        CURLOPT_SSL_VERIFYPEER => true,
        CURLOPT_HTTPHEADER     => ['Content-Type: application/x-www-form-urlencoded'],
    ]);
    $raw = curl_exec($ch);
    $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    if (!is_string($raw) || $code !== 200) {
        return false;
    }
    $decoded = json_decode($raw, true);
    return is_array($decoded) && ($decoded['success'] ?? false) === true;
}

$action = $routes['1'] ?? 'list';
if ($action === '') {
    $action = 'list';
}

// =========================================================================
// PUBLIC INTAKE ENDPOINT: ?_route=leads/submit (JSON POST from landing page)
// =========================================================================
if ($action === 'submit') {
    $allowedOrigins = [
        'https://fndsnet.com',
        'https://www.fndsnet.com',
        'http://localhost:3000',
        'http://127.0.0.1:3000',
        'http://localhost:5173',
        'http://127.0.0.1:5173',
    ];
    foreach (explode(',', (string)($config['api_cors_origins'] ?? '')) as $extraOrigin) {
        $extraOrigin = rtrim(trim($extraOrigin), '/');
        if ($extraOrigin !== '' && !in_array($extraOrigin, $allowedOrigins, true)) {
            $allowedOrigins[] = $extraOrigin;
        }
    }

    $reqOrigin = rtrim((string)($_SERVER['HTTP_ORIGIN'] ?? ''), '/');
    if ($reqOrigin !== '' && in_array($reqOrigin, $allowedOrigins, true)) {
        header('Access-Control-Allow-Origin: ' . $reqOrigin);
        header('Vary: Origin');
        header('Access-Control-Allow-Methods: POST, OPTIONS');
        header('Access-Control-Allow-Headers: Content-Type, Accept');
        header('Access-Control-Max-Age: 600');
    }

    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if ($method === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
    if ($method !== 'POST') {
        header('Allow: POST, OPTIONS');
        leads_json_response(405, ['ok' => false, 'error' => 'Method not allowed. Use POST.']);
    }

    $maxBytes = 16384;
    $rawBody = file_get_contents('php://input', false, null, 0, $maxBytes + 1);
    if ($rawBody === false || $rawBody === '') {
        leads_json_response(400, ['ok' => false, 'error' => 'Empty request body.']);
    }
    if (strlen($rawBody) > $maxBytes) {
        leads_json_response(413, ['ok' => false, 'error' => 'Request payload too large.']);
    }

    $input = json_decode($rawBody, true);
    if (!is_array($input)) {
        leads_json_response(400, ['ok' => false, 'error' => 'Invalid JSON payload.']);
    }

    $clientIp = leads_client_ip();

    // Optional Turnstile check: enforced whenever TURNSTILE_SECRET_KEY env var or appconfig leads_turnstile_secret_key is configured
    $turnstileSecret = trim((string)(getenv('TURNSTILE_SECRET_KEY') ?: ($config['leads_turnstile_secret_key'] ?? '')));
    if (strlen($turnstileSecret) >= 20 && $turnstileSecret !== 'replace-with-turnstile-secret-key') {
        $token = leads_clean_string($input['cf-turnstile-response'] ?? '');
        if (!leads_verify_turnstile($token, $clientIp, $turnstileSecret)) {
            leads_json_response(400, ['ok' => false, 'error' => 'Security verification failed. Please reload and try again.']);
        }
    }

    $catalog = leads_plan_catalog();
    $allowedSlots = [
        'Anytime',
        'Morning 8:00 AM - 12:00 PM',
        'Afternoon 1:00 PM - 5:00 PM',
    ];

    $planSlug     = leads_single_line(leads_clean_string($input['plan_slug'] ?? ''));
    $fullName     = leads_single_line(leads_clean_string($input['full_name'] ?? ''));
    $rawPhone     = leads_single_line(leads_clean_string($input['phone'] ?? ''));
    $phone        = preg_replace('/[\s\-()]+/', '', $rawPhone) ?? '';
    $email        = leads_single_line(leads_clean_string($input['email'] ?? ''));
    $barangay     = leads_single_line(leads_clean_string($input['barangay'] ?? ''));
    $landmark     = leads_single_line(leads_clean_string($input['landmark'] ?? ''));
    $installSlot  = leads_single_line(leads_clean_string($input['install_slot'] ?? 'Anytime'));
    $referralNote = leads_clean_string($input['referral_note'] ?? '');
    $rawLat       = $input['latitude'] ?? null;
    $rawLng       = $input['longitude'] ?? null;

    if (!array_key_exists($planSlug, $catalog)) {
        leads_json_response(422, ['ok' => false, 'error' => 'Selected fiber plan is not valid.']);
    }
    if (mb_strlen($fullName) < 2 || mb_strlen($fullName) > 120) {
        leads_json_response(422, ['ok' => false, 'error' => 'Full name must be between 2 and 120 characters.']);
    }
    if ($phone !== '' && !preg_match('/^(09\d{9}|\+639\d{9})$/', $phone)) {
        leads_json_response(422, ['ok' => false, 'error' => 'Please enter a valid Philippine mobile number (09XXXXXXXXX or +639XXXXXXXXX).']);
    }
    if ($email === '' || mb_strlen($email) > 160 || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        leads_json_response(422, ['ok' => false, 'error' => 'Please enter a valid email address.']);
    }
    if (mb_strlen($barangay) < 2 || mb_strlen($barangay) > 150) {
        leads_json_response(422, ['ok' => false, 'error' => 'Barangay / Purok must be between 2 and 150 characters.']);
    }
    if (mb_strlen($landmark) > 200) {
        leads_json_response(422, ['ok' => false, 'error' => 'Nearby landmark must not exceed 200 characters.']);
    }
    if (!in_array($installSlot, $allowedSlots, true)) {
        leads_json_response(422, ['ok' => false, 'error' => 'Preferred installation schedule is not valid.']);
    }
    if (mb_strlen($referralNote) > 500) {
        leads_json_response(422, ['ok' => false, 'error' => 'Referral note must not exceed 500 characters.']);
    }
    if (!is_numeric($rawLat) || !is_numeric($rawLng)) {
        leads_json_response(422, ['ok' => false, 'error' => 'Valid map pin coordinates are required.']);
    }

    $latitude  = round((float)$rawLat, 6);
    $longitude = round((float)$rawLng, 6);
    if ($latitude < -90.0 || $latitude > 90.0 || $longitude < -180.0 || $longitude > 180.0) {
        leads_json_response(422, ['ok' => false, 'error' => 'Map coordinates are out of valid bounds.']);
    }

    $planMeta  = $catalog[$planSlug];
    $planId    = (int)$planMeta['plan_id'];
    $planLabel = (string)$planMeta['label'];

    try {
        leads_ensure_table();

        // Rate-limit: max 5 submissions per IP per hour
        $recentCount = ORM::for_table('tbl_pending_applications')
            ->where('ip_address', $clientIp)
            ->where_raw('created_at >= (NOW() - INTERVAL 1 HOUR)')
            ->count();

        if ($recentCount >= 5) {
            leads_json_response(429, [
                'ok'    => false,
                'error' => 'Too many applications submitted from your connection. Please wait an hour and try again.',
            ]);
        }

        $app = ORM::for_table('tbl_pending_applications')->create();
        $app->plan_slug     = $planSlug;
        $app->plan_id       = $planId;
        $app->full_name     = $fullName;
        $app->phone         = $phone;
        $app->email         = $email;
        $app->barangay      = $barangay;
        $app->landmark      = $landmark;
        $app->latitude      = number_format($latitude, 6, '.', '');
        $app->longitude     = number_format($longitude, 6, '.', '');
        $app->install_slot  = $installSlot;
        $app->referral_note = $referralNote !== '' ? $referralNote : null;
        $app->status        = 'pending';
        $app->ip_address    = $clientIp;
        $app->save();

        $referenceId = (int)$app->id();
    } catch (Throwable $e) {
        error_log('leads/submit DB error: ' . $e->getMessage());
        leads_json_response(500, ['ok' => false, 'error' => 'Failed to save your application. Please try again shortly.']);
    }

    // Non-blocking Telegram notification via PHPNuxBill
    try {
        if (class_exists('Message') && method_exists('Message', 'sendTelegram') && !empty($config['telegram_bot'])) {
            $mapsUrl = sprintf('https://maps.google.com/?q=%s,%s', number_format($latitude, 6, '.', ''), number_format($longitude, 6, '.', ''));
            $safeNote = $referralNote !== '' ? leads_single_line($referralNote) : '';
            $lines = array_filter([
                "New Fiber Lead #{$referenceId}",
                "Plan: {$planLabel}",
                "Name: {$fullName}",
                $phone !== '' ? "Mobile: {$phone}" : null,
                "Email: {$email}",
                "Barangay: {$barangay}",
                $landmark !== '' ? "Landmark: {$landmark}" : null,
                "Schedule: {$installSlot}",
                $safeNote !== '' ? "Note: {$safeNote}" : null,
                "Map Pin: {$mapsUrl}",
            ]);
            Message::sendTelegram(implode("\n", $lines));
        }
    } catch (Throwable $e) {
        error_log('leads/submit Telegram error: ' . $e->getMessage());
    }

    leads_json_response(201, [
        'ok'           => true,
        'reference_id' => $referenceId,
    ]);
}

// =========================================================================
// ADMIN ROUTES: require authentication & staff role
// =========================================================================
_admin();
$ui->assign('_title', Lang::T('Leads'));
$ui->assign('_system_menu', 'leads');
$ui->assign('_admin', $admin);

if (!in_array($admin['user_type'], ['SuperAdmin', 'Admin', 'Agent', 'Sales'], true)) {
    _alert(Lang::T('You do not have permission to access this page'), 'danger', 'dashboard');
}

leads_ensure_table();
$planCatalog = leads_plan_catalog();
$validStatuses = ['pending', 'surveyed', 'installed', 'rejected'];

switch ($action) {
    case 'view':
        $id = (int)($routes['2'] ?? 0);
        $lead = ORM::for_table('tbl_pending_applications')->find_one($id);
        if (!$lead) {
            r2(getUrl('leads/list'), 'e', Lang::T('Lead not found'));
        }
        $matchedCustomer = null;
        if (!empty($lead->email)) {
            $matchedCustomer = ORM::for_table('tbl_customers')->where('email', $lead->email)->find_one();
        }
        $ui->assign('lead', $lead);
        $ui->assign('matched_customer', $matchedCustomer);
        $ui->assign('plan_catalog', $planCatalog);
        $ui->assign('statuses', $validStatuses);
        $ui->assign('csrf_token', Csrf::generateAndStoreToken());
        $ui->assign('xheader', '');
        $ui->assign('xfooter', '<script src="' . APP_URL . '/ui/ui_custom/maps/cuartero-geo.js"></script><script src="' . APP_URL . '/ui/ui_custom/maps/cuartero-map.js"></script>');
        $ui->assign('_title', Lang::T('Lead') . ' #' . $lead->id);
        $ui->display('admin/leads/view.tpl');
        break;

    case 'status':
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid request method'));
        }
        $csrf_token = _post('csrf_token');
        if (!Csrf::check($csrf_token)) {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid or Expired CSRF Token') . '.');
        }
        $id = (int)($routes['2'] ?? _post('id'));
        $newStatus = strtolower(trim((string)_post('status')));
        $returnTo = _post('return_to') === 'view' ? 'leads/view/' . $id : 'leads/list';

        $lead = ORM::for_table('tbl_pending_applications')->find_one($id);
        if (!$lead) {
            r2(getUrl('leads/list'), 'e', Lang::T('Lead not found'));
        }
        if (!in_array($newStatus, $validStatuses, true)) {
            r2(getUrl($returnTo), 'e', Lang::T('Invalid status'));
        }
        $lead->status = $newStatus;
        $lead->save();
        _log('Updated Lead #' . $id . ' (' . $lead->full_name . ') status to ' . $newStatus, $admin['user_type'], $admin['id']);
        r2(getUrl($returnTo), 's', Lang::T('Lead status updated'));
        break;

    case 'convert':
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid request method'));
        }
        $csrf_token = _post('csrf_token');
        if (!Csrf::check($csrf_token)) {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid or Expired CSRF Token') . '.');
        }
        $id = (int)($routes['2'] ?? _post('id'));
        $lead = ORM::for_table('tbl_pending_applications')->find_one($id);
        if (!$lead) {
            r2(getUrl('leads/list'), 'e', Lang::T('Lead not found'));
        }

        // Generate a clean unique username
        $baseUser = strtolower(preg_replace('/[^a-z0-9]+/i', '', (string)$lead->full_name));
        if (strlen($baseUser) < 3) {
            $baseUser = 'lead' . $lead->id;
        }
        $baseUser = substr($baseUser, 0, 20);
        $username = $baseUser;
        $suffix = 1;
        while (ORM::for_table('tbl_customers')->where('username', $username)->find_one()) {
            $username = $baseUser . $suffix;
            $suffix++;
        }

        $addressParts = array_filter([trim((string)$lead->barangay), trim((string)$lead->landmark)]);
        $password = Password::_gen();

        $c = ORM::for_table('tbl_customers')->create();
        $c->username       = $username;
        $c->password       = $password;
        $c->pppoe_username = $username;
        $c->pppoe_password = $password;
        $c->pppoe_ip       = '';
        $c->fullname       = (string)$lead->full_name;
        $c->address        = implode(' — ', $addressParts);
        $c->city           = 'Cuartero';
        $c->district       = (string)$lead->barangay;
        $c->state          = 'Capiz';
        $c->zip            = '5811';
        $c->phonenumber    = !empty($lead->phone) ? Lang::phoneFormat((string)$lead->phone) : '';
        $c->email          = (string)$lead->email;
        $c->coordinates    = $lead->latitude . ', ' . $lead->longitude;
        $c->account_type   = 'Personal';
        $c->balance        = 0;
        $c->service_type   = 'PPPoE';
        $c->auto_renewal   = 1;
        $c->status         = 'Active';
        $c->created_by     = $admin['id'];
        $c->save();

        $lead->status = 'installed';
        $lead->save();

        _log('Converted Lead #' . $id . ' (' . $lead->full_name . ') to Customer #' . $c->id . ' (' . $username . ')', $admin['user_type'], $admin['id']);
        $editToken = Csrf::generateAndStoreToken();
        r2(getUrl('customers/edit/' . $c->id . '&token=' . $editToken), 's', Lang::T('Lead converted to customer. Review PPPoE credentials and save.'));
        break;

    case 'delete':
        if (!in_array($admin['user_type'], ['SuperAdmin', 'Admin'], true)) {
            r2(getUrl('leads/list'), 'e', Lang::T('You do not have permission to delete leads'));
        }
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid request method'));
        }
        $csrf_token = _post('csrf_token');
        if (!Csrf::check($csrf_token)) {
            r2(getUrl('leads/list'), 'e', Lang::T('Invalid or Expired CSRF Token') . '.');
        }
        $id = (int)($routes['2'] ?? _post('id'));
        $lead = ORM::for_table('tbl_pending_applications')->find_one($id);
        if (!$lead) {
            r2(getUrl('leads/list'), 'e', Lang::T('Lead not found'));
        }
        $name = $lead->full_name;
        $lead->delete();
        _log('Deleted Lead #' . $id . ' (' . $name . ')', $admin['user_type'], $admin['id']);
        r2(getUrl('leads/list'), 's', Lang::T('Lead deleted'));
        break;

    case 'list':
    default:
        $filter = strtolower(trim((string)_req('status', 'all')));
        if ($filter !== 'all' && !in_array($filter, $validStatuses, true)) {
            $filter = 'all';
        }
        $search = trim((string)_req('search', ''));

        // Status counts for metric cards
        $statusCounts = [
            'pending'   => 0,
            'surveyed'  => 0,
            'installed' => 0,
            'rejected'  => 0,
        ];
        $rows = ORM::for_table('tbl_pending_applications')
            ->select_expr('status', 'st')
            ->select_expr('COUNT(*)', 'cnt')
            ->group_by('status')
            ->find_array();
        $totalLeads = 0;
        foreach ($rows as $row) {
            $st = $row['st'] ?? '';
            $cnt = (int)($row['cnt'] ?? 0);
            if (isset($statusCounts[$st])) {
                $statusCounts[$st] = $cnt;
            }
            $totalLeads += $cnt;
        }

        $query = ORM::for_table('tbl_pending_applications')->order_by_desc('id');
        if ($filter !== 'all') {
            $query->where('status', $filter);
        }
        if ($search !== '') {
            $like = '%' . str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $search) . '%';
            $query->where_raw(
                '(full_name LIKE ? OR email LIKE ? OR phone LIKE ? OR barangay LIKE ? OR landmark LIKE ? OR plan_slug LIKE ? OR CAST(id AS CHAR) LIKE ?)',
                [$like, $like, $like, $like, $like, $like, $like]
            );
        }

        $leads = Paginator::findMany($query, ['status' => $filter, 'search' => $search], 20, '', true);

        $ui->assign('leads', $leads);
        $ui->assign('filter', $filter);
        $ui->assign('search', $search);
        $ui->assign('status_counts', $statusCounts);
        $ui->assign('total_leads', $totalLeads);
        $ui->assign('statuses', $validStatuses);
        $ui->assign('plan_catalog', $planCatalog);
        $ui->assign('csrf_token', Csrf::generateAndStoreToken());
        $ui->display('admin/leads/list.tpl');
        break;
}
