<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function (RouteCollection $routes) {
    // Public auth & catalog endpoints
    $routes->post('auth/register', 'Auth::register');
    $routes->post('auth/login', 'Auth::login');
    $routes->post('auth/google', 'Auth::google');
    $routes->post('auth/logout', 'Auth::logout');
    $routes->post('auth/forgot-password', 'Auth::forgotPassword');
    $routes->post('auth/reset-password', 'Auth::resetPassword');

    $routes->get('categories', 'Catalog::categories');
    $routes->get('products', 'Catalog::products');
    $routes->get('products/(:num)', 'Catalog::product/$1');

    // Protected endpoints (Bearer token required)
    $routes->group('', ['filter' => 'apiauth'], static function (RouteCollection $routes) {
        $routes->get('profile', 'Profile::show');
        $routes->put('profile', 'Profile::update');
        $routes->post('profile/photo', 'Profile::uploadPhoto');
        $routes->delete('profile/photo', 'Profile::removePhoto');

        $routes->get('cart', 'Cart::index');
        $routes->post('cart', 'Cart::add');
        $routes->put('cart/(:num)', 'Cart::update/$1');
        $routes->delete('cart/(:num)', 'Cart::remove/$1');
        $routes->delete('cart', 'Cart::clear');

        $routes->get('orders', 'Orders::index');
        $routes->post('orders', 'Orders::create');
        $routes->post('orders/(:segment)/status', 'Orders::updateStatus/$1');
        $routes->post('payments/create', 'Payments::create');

        $routes->get('wishlist', 'Wishlist::index');
        $routes->post('wishlist/(:num)', 'Wishlist::toggle/$1');

        $routes->get('notifications', 'Notifications::index');
        $routes->post('notifications/read-all', 'Notifications::markAllRead');
        $routes->post('notifications/(:num)/read', 'Notifications::markRead/$1');
        $routes->delete('notifications/(:num)', 'Notifications::delete/$1');
    });
});
