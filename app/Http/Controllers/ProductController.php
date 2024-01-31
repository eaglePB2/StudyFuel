<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Validation\Rule;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class ProductController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {

        //
        $products = Product::with('product_status', 'partner')->get();
        return view('admin.products.index', compact('products'));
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
        try {
            // Validate the incoming request
            $request->validate([
                'partner_id' => ['required', 'numeric'],
                'name' => ['required', 'string', 'max:255'],
                'tags' => ['required', 'array', 'present', 'max:255'],
                'description' => ['nullable', 'string'],
                'price' => ['required', 'numeric'],
                'capsule_image' => ['nullable', 'string'],
                'product_status_id' => ['required', 'numeric'],
                // Add any other validation rules for additional fields
            ]);

            if ($request->ajax()) {
                // Create a new product instance and fill it with the validated data
                $product = new Product;
                $product->partner_id = $request->input('partner_id');
                $product->name = $request->input('name');
                $product->tags = $request->input('tags');
                $product->description = $request->input('description');
                $product->price = $request->input('price');
                $product->capsule_image = $request->input('capsule_image');
                $product->product_status_id = $request->input('product_status_id');

                // Save the product to the database
                $product->save();

                // Redirect to the product index page with a success message
                return response()->json(['success' => 'Product added successfully.']);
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
    public function show(Product $product)
    {
        //
        return view('admin.products.view', compact('product'));
    }

    public function showTrash()
    {
        //
        $products = Product::onlyTrashed()->get();
        return view('admin.products.trash', compact('products'));
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Product $product)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Product $product)
    {
        //
        try {

            $requestData = $request->all();

            $originalData = $product->toArray();

            if ($requestData == $originalData) {
                return response()->json(['success' => 'No changes made.']);
            }
            // Validate the incoming request
            $request->validate([
                'partner_id' => ['required', 'numeric'],
                'name' => ['required', 'string', 'max:255'],
                'tags' => ['nullable', 'string'],
                'description' => ['nullable', 'string'],
                'price' => ['required', 'numeric'],
                'capsule_image' => ['nullable', 'string'],
                'product_status_id' => ['required', 'numeric'],
                // Add any other validation rules for additional fields
            ]);

            // Update the product with the validated data
            $product->partner_id = $request->input('partner_id');
            $product->name = $request->input('name');
            $product->tags = $request->input('tags');
            $product->description = $request->input('description');
            $product->price = $request->input('price');
            $product->capsule_image = $request->input('capsule_image');
            $product->product_status_id = $request->input('product_status_id');

            // Save the updated product to the database
            $product->update();

            // Redirect to the product index page with a success message
            return response()->json(['success' => 'Product Updated successfully.']);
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
    public function destroy(Product $product)
    {
        //
        try {

            if ($product->role_id == 1) {
                throw new \Exception('Delete is not allowed for SuperAdmin accounts.');
            }

            // Delete product in MySQL
            $product->product_status_id = 2;
            $product->save();
            $product->delete();

            return response()->json(['success' => 'Product Successfully Deactivated ']);
        } catch (\Exception $e) {
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
            } else {
                $errorMessages[] = $e->getMessage();
            }
            return response()->json(['errors' => $errorMessages], 500);
        }
    }

    public function restoreTrash($id)
    {
        try {

            // Restore product in MySQL
            $productTrashed = Product::withTrashed()->find($id);
            $productTrashed->product_status_id = 1;
            $productTrashed->restore();

            return response()->json(['success' => 'Product Successfully Activated ']);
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
