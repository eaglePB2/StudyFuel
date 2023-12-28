<?php

namespace App\Http\Controllers;

use App\Models\Method;
use App\Models\Methods;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class MethodsController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $methods = Method::all();
        return view('admin.payment_types.index', compact('methods'));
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
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(Methods $methods)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Methods $methods)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Methods $methods)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Method $methods)
    {
        //
        try {
            //Delete method in Firebase
            $auth = Firebase::project('merchantfuel')->auth();
            $uid = Method::find($methods->id)->firebase_token;
            $auth->disableUser($uid);

            $methods->delete();

            return response()->json(['message' => 'Method deleted successfully']);
        } catch (\Exception $e) {

            $errorMessages[] = $e->getMessage();
            return response()->json(['message' => $errorMessages]);
        }
    }

    public function restoreTrash($id)
    {
        try {
            $methodTrashed = Method::withTrashed()->find($id);
            $methodTrashed->restore();

            return response()->json(['message' => 'Method Restored successfully']);
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }
}

