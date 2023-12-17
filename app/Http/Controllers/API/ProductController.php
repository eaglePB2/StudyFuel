<?php

namespace App\Http\Controllers\API;

use App\Models\Partner;
use App\Models\Product;
use Illuminate\Http\Request;
use Hamcrest\Core\HasToString;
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
        // get the data from the database in the products table and the product_status table using the product_status relationship
        $products = Product::with('product_status')->get()->all();


        return response()->json($products);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        try {
            //
            $request->validate([
                'firebase_token' => ['required', 'exists:partners,firebase_token'],
                'name' => [
                    'required',
                    'string',
                    'max:255',
                    Rule::unique('products')->where(function ($query) use ($request) {
                        // Add a condition to check for the same partner_id
                        $query->where('partner_id', $request->input('partner_id'));
                    }),
                ],
                'tags' => ['required', 'string', 'present', 'max:255'],
                'description' => ['required', 'string'],
                'price' => ['required', 'numeric'],
                // 'capsule_image' => ['required', 'image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048'], // 'image|mimes:jpeg,png,jpg,gif,svg|max:2048
            ]);

            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                if ($partner != null) {
                    //Action
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $product = new Product();
                    $product->partner_id = $partner->id;
                    $product->name = $request->name;
                    $product->tags = $request->tags;
                    $product->description = $request->description;
                    $product->price = $request->price;
                    $product->product_status_id = 1;
                    $product->capsule_image = $request->capsule_image;
                    $product->save();

                    return resp([], "Product created successfully");
                } else {
                    return resp([], "Partner Not Matched");
                }
            }
        } catch (\Exception $e) {
            // Check if it's a ValidationException (form validation errors)
            if ($e instanceof ValidationException) {
                $errorMessages = $e->validator->errors()->all();
                $errorMessage = implode(', ', $errorMessages);
            } else {
                $errorMessages[] = $e->getMessage();
                $errorMessage = implode(', ', $errorMessages);
            }
            return resp([], $errorMessage, false);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Product $product)
    {
        //
        $product = Product::with('product_status')->find($product->partner_id)->get()->toArray();
        return resp($product, "Successfully");
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Product $product)
    {
        //
        try {
            $request->validate([
                'firebase_token' => ['required', 'exists:partners,firebase_token'],
                'name' => [
                    'required',
                    'string',
                    'max:255',
                    Rule::unique('products')->where(function ($query) use ($request) {
                        // Add a condition to check for the same partner_id
                        $query->where('partner_id', $request->input('partner_id'));
                    })->ignore($request->input('product_id')), // Ignore the current product by ID
                ],
                'tags' => ['required', 'string', 'present', 'max:255'],
                'description' => ['required', 'string'],
                'price' => ['required', 'numeric'],
                // 'capsule_image' => ['required', 'image', 'mimes:jpeg,png,jpg,gif,svg', 'max:2048'],
            ]);


            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                if ($partner != null) {
                    //Action
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $product = Product::where('partner_id', $partner->id)->find($product->id);
                    $product->name = $request->name;
                    $product->tags = $request->tags;
                    $product->description = $request->description;
                    $product->price = $request->price;
                    $product->capsule_image = $request->capsule_image;
                    $product->update();

                    return resp([], "Product updated successfully");
                } else {
                    return resp([], "Partner Not Matched");
                }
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
    public function destroy(Product $product, Request $request)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                $partnerID = Partner::where('firebase_token', $firebase_token)->first()->id;
                if ($partner != null) {
                    //Action
                    // Check if the product is associated with a partner
                    $partner = $product->partner; // Assuming you have a relationship set up
                    // Check if the partner meets your criteria (e.g., has a specific ID)

                    if ($partner->id == $partnerID) {
                        return response()->json(['message' => 'Product cannot be deleted because it does not belong to the desired partner'], 422);
                    }

                    // Check if the product is soft-deleted
                    if ($product->trashed()) {
                        return response()->json(['message' => 'Product is not deleted because it is active'], 422);
                    } else {
                        // Delete Product in MySQL using the DELETE method
                        $product->delete();
                        return response()->json(['message' => 'Product deleted successfully'], 200);
                    }

                    return resp([], "Product updated successfully");
                } else {
                    return resp([], "Partner Not Matched");
                }
            }
        } catch (\Exception $e) {
            $errorMessages[] = $e->getMessage();
            $errorMessages = implode(', ', $errorMessages);
            return resp([], $errorMessages, false);
        }
    }
}
