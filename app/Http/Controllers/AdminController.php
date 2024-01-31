<?php

namespace App\Http\Controllers;

use App\Models\Admin;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\File;
use Illuminate\Validation\ValidationException;

class AdminController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $admins = Admin::all();
        return view('admin.admins.index', compact('admins'));
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {

        try {
            $request->validate([
                'name' => ['required', 'string', 'max:255'],
                'email' => ['required', 'lowercase', 'regex:/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/','string','email', 'max:255', 'unique:admins,email'],
                'phone' => ['required', 'string', 'regex:/^[0-9]{1,11}$/','unique:admins,phone'],
                'role_id' => ['required', 'numeric'],
                'password' => ['required', 'string', 'min:8'],
                // Add any other validation rules for additional fields

                // Note: You might want to add 'confirmed' rule for password confirmation if needed
            ]);

            if ($request->file('admin_image')) {
                $request->validate([
                    'admin_image' => ['required', 'image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048']
                ]);
            }

            if ($request->ajax()) {
                if ($request->input('role_id') == 1) {
                    throw new \Exception('There is only one SuperAdmin account.');
                }

                if ($request->file('admin_image')) {
                    $image = $request->file('admin_image');
                    $filename = uniqid() . '.' . $image->getClientOriginalExtension();
                    // Store the image in the public/images/admin directory
                    $image->move(public_path('images\admin'), $filename);

                    // Store the path in the database
                    $path = 'images/admin/' . $filename;
                } else {
                    $path = 'images/default/profile_icon.png';
                }


                // Create New Admin in MySQL
                $admin = new Admin;
                $admin->name = $request->input('name');
                $admin->email = $request->input('email');
                $admin->phone = $request->input('phone');
                $admin->password = "StudyfuelAdmin123";
                $admin->role_id = $request->input('role_id');
                $admin->admin_image = $path;
                // Add other fields based on your admin schema

                // Save admin
                $admin->save();

                return response()->json(['success' => 'Admin added successfully.']);
            }
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Admin $admin)
    {
        //
        return view('admin.admins.view', compact('admin'));
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Admin $admin)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Admin $admin)
    {
        //
        try {
            // if($admin->role_id = 1 ){
            //     return response()->json(['error' => 'Edit is not allowed for SuperAdmin accounts.']);
            // }
            $validatedData = $request->validate([
                'name' => ['required', 'string', 'max:255'],
                'email' => ['required', 'string' ,'lowercase', 'regex:/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/', 'email', 'max:255', Rule::unique('admins')->ignore($admin->id)],
                'phone' => ['required', 'regex:/^[0-9]{1,11}$/', 'max:11', Rule::unique('admins')->ignore($admin->id)],
                'password' => ['nullable', 'string', 'min:8'],
                'role_id' => ['required', 'exists:roles,id'], // Adjust 'roles' to your actual roles table name
                'admin_image' => ['nullable', 'image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048'],
            ]);
            if ($request->ajax()) {
                if ($admin->isSuperadmin()) {
                    throw new \Exception('Edit is not allowed for SuperAdmin accounts.');
                } else {
                    if ($request->file('admin_image')) {
                        // For other roles, update all fields except role_id
                        $image = $request->file('admin_image');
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
                    $admin->name = $validatedData['name'];
                    $admin->email = $validatedData['email'];
                    $admin->phone = $validatedData['phone'];
                }
                $admin->update();

                return response()->json(['success' => 'Admin Updated successfully.']);
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Admin $admin)
    {
        try {

            if ($admin->isSuperadmin()) {
                throw new \Exception('Delete is not allowed for SuperAdmin accounts.');
            }

            // Delete Admin in MySQL
            $admin->delete();

            return response()->json(['success' => 'Admin Successfully Deactivated ']);
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    public function showTrash()
    {
        $admins = Admin::onlyTrashed()->get();
        return view('admin.admins.trash', compact('admins'));
    }

    public function restoreTrash($id)
    {
        try {
            // Restore Admin in MySQL
            $adminTrashed = Admin::withTrashed()->find($id);
            $adminTrashed->restore();

            return response()->json(['success' => 'Admin Successfully Activated ']);
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    public function resetpassword(Admin $admin)
    {
        try {

            if ($admin->isSuperadmin()) {
                throw new \Exception('Password reset is not allowed for SuperAdmin accounts.');
            }

            // Update Partner in MySQL
            $admin->password = 'StudyfuelAdmin123';

            // Save $admin
            $admin->update();

            return response()->json(['success' => 'Password Reseted Successfully.']);
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }
}
