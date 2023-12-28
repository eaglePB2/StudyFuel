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
                'tags' => ['nullable', 'string'],
                'description' => ['nullable', 'string'],
                'price' => ['required', 'numeric'],
                'capsule_image' => ['nullable', 'string'],
                'product_status_id' => ['required', 'numeric'],
                // Add any other validation rules for additional fields
            ]);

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
            return redirect()->route('products.index')->with('success', 'Product added successfully.');
        } catch (\Exception $e) {
            // Handle any exceptions and display an error message
            return redirect()->back()->with('error', $e->getMessage());
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Product $product)
    {
        //
        return view('admin.products.view', compact('products'));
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
            return redirect()->route('products.index')->with('success', 'Product updated successfully.');
        } catch (\Exception $e) {
            // Handle any exceptions and display an error message
            return redirect()->back()->with('error', $e->getMessage());
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Product $product)
    {
        //
        try {
            // Delete the product from the database
            $product->delete();

            // Redirect to the product index page with a success message
            return redirect()->route('products.index')->with('success', 'Product deleted successfully.');
        } catch (\Exception $e) {
            // Handle any exceptions and display an error message
            return redirect()->back()->with('error', $e->getMessage());
        }
    }
}
