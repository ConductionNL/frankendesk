<?php
// SPDX-FileCopyrightText: 2026 Conduction B.V.
// SPDX-License-Identifier: EUPL-1.2
//
// The installation is baked into the image, so the values that differ per
// deployment come from the environment instead of from the install.
$CONFIG = [
	'trusted_domains' => array_values(array_filter(explode(' ', getenv('NEXTCLOUD_TRUSTED_DOMAINS') ?: 'localhost 127.0.0.1 nextcloud'))),
	// Euro-Office: the browser loads the editor from OFFICE_URL, Nextcloud and
	// the document server reach each other by service name.
	'eurooffice' => [
		'DocumentServerUrl' => getenv('OFFICE_URL') ?: 'http://localhost:8701/',
		'DocumentServerInternalUrl' => 'http://office/',
		'StorageUrl' => 'http://nextcloud/',
		'jwt_secret' => getenv('OFFICE_JWT_SECRET') ?: 'frankendesk-office-demo-secret-change-me',
	],
	'user_oidc' => [
		'login_label' => 'Log in with {name}',
	],
];
