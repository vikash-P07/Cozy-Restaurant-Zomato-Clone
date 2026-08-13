<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class CmsController extends Controller
{
    public function landing()
    {
        return view('cms.landing');
    }

    public function banners()
    {
        return view('cms.banners');
    }

    public function notifications()
    {
        return view('cms.notifications');
    }
}
