<?php

namespace App\Http\Controllers;

use Dotenv\Validator;
use Illuminate\View\View;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Http\RedirectResponse;
use Illuminate\Support\Facades\Redirect;
use RealRashid\SweetAlert\Facades\Alert;
use App\Http\Requests\ProfileUpdateRequest;
use Illuminate\Support\Facades\File;
use Illuminate\Validation\ValidationException;

class ProfileController extends Controller
{

    public function index()
    {
        $admin = Auth::user();
        return view('profile.index', compact('admin'));
    }

    /**
     * Update the user's profile information.
     */
    public function updateProfile(Request $request)
    {

        try {
            $request->validate([
                'name' => ['required', 'string', 'max:255', Rule::unique('admins')->ignore(Auth::user()->id)],
                'phone' => ['required', 'string', 'max:255', Rule::unique('admins')->ignore(Auth::user()->id)],
            ]);
            if ($request->admin_image != null ) {
                $request->validate([
                    'admin_image' => ['required', 'image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048']
                ]);
            }
            $admin = Auth::user();
            $admin->name = $request->name;
            if ($request->admin_image != null ) {
                // For other roles, update all fields except role_id
                $image = $request->admin_image;
                $filename = uniqid() . '.' . $image->getClientOriginalExtension();

                if ($admin->admin_image != null) {
                    // Delete the old image
                    File::delete(public_path($admin->admin_image));
                }

                // Store the image in the public/images/admin directory
                $image->move(public_path('images\admin'), $filename);

                // Store the path in the database
                $path = 'images/admin/' . $filename;

                $admin->admin_image = $path;
            }
            $admin->phone = $request->phone;
            $request->user()->update();

            Alert::success('Success', 'Profile updated successfully');

            return Redirect::route('profile.index');
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
                $errorMessages = implode(' ', $errorMessages);

            } else {
                $errorMessages[] = $e->getMessage();

            }
            Alert::error('Error', $errorMessages);

            return Redirect::route('profile.index');
        }
    }


    /**
     * Update the user's password.
     */
    public function updatePassword(Request $request)
    {

        try {
                $errorMessages = [];
                if($request->password != $request->password_confirmation){
                    $errorMessages[] = 'Password and confirm password does not match';
                }

                if(strlen($request->password) < 8){
                    $errorMessages[] ='Password must be at least 8 characters';
                }

                if(password_verify($request->password, Auth::user()->password)){
                    $errorMessages[] ='New password cannot be the same as old password';
                }
                $admin = Auth::user();
                if(!password_verify($request->current_password, $admin->password)){
                    $errorMessages[] ='Current password does not match';
                }

                if(!empty($errorMessages)){
                    $errorMessages = implode('. ', $errorMessages);
                    throw new \Exception($errorMessages);
                }


            if (password_verify($request->current_password, $admin->password)) {
                $admin->password = $request->password;
                $request->user()->save();

                Alert::success('Success', 'Password updated successfully');

                return Redirect::route('profile.index');
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages = $e->getMessage();
            }
            Alert::error('Error', $errorMessages);

            return Redirect::route('profile.index')->withInput();
        }
    }



    /**
     * Display the user's profile form.
     */
    public function edit(Request $request): View
    {
        return view('profile.edit', [
            'user' => $request->user(),

        ]);
    }

    /**
     * Update the user's profile information.
     */
    // public function update(ProfileUpdateRequest $request): RedirectResponse
    // {
    //     $request->user()->fill($request->validated());

    //     if ($request->user()->isDirty('email')) {
    //         $request->user()->email_verified_at = null;
    //     }

    //     $request->user()->save();

    //     return Redirect::route('profile.edit');
    // }

    /**
     * Delete the user's account.
     */
    // public function destroy(Request $request): RedirectResponse
    // {
    //     $request->validateWithBag('userDeletion', [
    //         'password' => ['required', 'current_password'],
    //     ]);

    //     $user = $request->user();

    //     Auth::logout();

    //     $user->delete();

    //     $request->session()->invalidate();
    //     $request->session()->regenerateToken();

    //     return Redirect::to('/');
    // }
}
