<?php

namespace App\Http\Controllers;

use App\Models\Method;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Illuminate\Validation\ValidationException;

class MethodController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $methods = Method::withTrashed()->get();
        return view('admin.payment_types.index', compact('methods'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Method $method)
    {
        //
        try {
            $method->delete();

            return response()->json(['success' => 'Method Successfully Deactivated ']);
        } catch (\Exception $e) {

            $errorMessages[] = $e->getMessage();
            return response()->json(['errors' => $errorMessages]);
        }

    }

    public function restoreTrash($id)
    {
        try {
            $methodTrashed = Method::withTrashed()->find($id);
            $methodTrashed->restore();

            return response()->json(['success' => 'Method Successfully Activated ']);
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

