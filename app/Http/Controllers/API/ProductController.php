<?php

namespace App\Http\Controllers\API;

use App\Models\ToPay;
use App\Models\Partner;
use App\Models\Product;
use Illuminate\Http\Request;
use App\Models\ProductStatus;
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
        $products = Product::with(['product_status', 'partner' => function ($query) {
            $query->select(
                'id',
                'shop_name',
                'address',
            ); // Select only the necessary columns from the 'partner' table
        }])->get()->map(function ($product) {
            $product->rating = $product->rate();
            $product->rating_detail = $product->ratings()->with('members')->get()->toArray();
            return $product;
        })->toArray();


        return response()->json($products);
    }

    public function productIndex()
    {
        $products = Product::with(['product_status', 'partner' => function ($query) {
            $query->select(
                'id',
                'shop_name',
                'address',
            ); // Select only the necessary columns from the 'partner' table
        }])
            ->whereHas('product_status', function ($query) {
                $query->where('name', 'active');
            })
            ->whereHas('activatedPartner') // Only get the products which have an activated partner
            ->get()->map(function ($product) {
                $product->rating = $product->rate();
                $product->rating_detail = $product->ratings()->with('members')->get()->toArray();
                return $product;
            })->toArray();

        // Return the data which matches the condition
        return resp($products, "Successfully");
    }


    public function productStatus()
    {
        //
        $productStatus = ProductStatus::all();
        return response()->json($productStatus);
    }

    public function getTopTags()
    {
        $tagsString = Product::pluck('tags')->all();

        $tagsArray = [];

        foreach ($tagsString as $tags) {
            // Split the string into an array of tags
            $tags = explode(',', $tags);

            // Convert each tag to lowercase (or uppercase)
            $tags = array_map('strtolower', $tags);

            // Merge the lowercase tags into the $tagsArray
            $tagsArray = array_merge($tagsArray, $tags);
        }

        // Count the occurrences of each tag
        $tagCounts = array_count_values($tagsArray);

        // Identify the top 10 most common tags
        arsort($tagCounts); // Sort the array in descending order by count

        $topTags = array_slice(array_keys($tagCounts), 0, 10, true);

        // Make the first character of each tag in $topTags uppercase
        $topTags = array_map('ucwords', $topTags);

        // Return the top 10 tags
        return resp($topTags, "Successfully");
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
                'quantity' => ['required', 'numeric'], // Add quantity to the validation
                'description' => ['required', 'string'],
                'price' => ['required', 'numeric'],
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
                    $product->quantity = $request->quantity;
                    $product->tags = $request->tags;
                    $product->description = $request->description;
                    $product->price = $request->price;
                    $product->product_status_id = 2;
                    $product->addMediaFromBase64($request->capsule_image)->toMediaCollection('productImage');
                    $product->save();

                    $product = Product::where('partner_id', $partner->id)->find($product->id);
                    $product->capsule_image = $product->productImage->ori_img;
                    $product->update();

                    return resp([], "Product created successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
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
        $product = Product::with('product_status')->find($product->id)->toArray();
        return resp($product, "Successfully");
    }

    /**
     * Display the specified resource of trashed.
     */
    public function showTrash(Product $product, Request $request)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                $partnerFirebaseToken = Partner::where('firebase_token', $firebase_token)->first()->firebase_token;
                $partnerID = Partner::where('firebase_token', $firebase_token)->first()->id;
                if ($partner != null) {
                    //Action
                    if ($partnerFirebaseToken == $firebase_token) {
                        $product = Product::with('product_status')->onlyTrashed()->where('partner_id', $partnerID)->get()->toArray();
                        if ($product == null) {
                            return resp([], "That is no trashed product");
                        }
                        return resp($product, "Successfully");
                    } elseif ($partnerFirebaseToken != $firebase_token) {
                        return resp([], "Product cannot be showed because it does not belong to the desired partner firebase token", false);
                    }
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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
                'quantity' => ['required', 'numeric'], // Add quantity to the validation
                'description' => ['required', 'string'],
                'price' => ['required', 'numeric'],
            ]);


            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                if ($partner != null) {
                    //Action
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    if ($product->partner_id != $partner->id) {
                        return resp([], "Product cannot be updated because it does not belong to the desired partner", false);
                    }
                    $product = Product::where('partner_id', $partner->id)->find($product->id);
                    $topay = ToPay::where('product_id', $product->id)->where('is_paid', false)->where('status', null)->get();
                    if ($topay != null) {
                        $holdquantity = 0;
                        foreach ($topay as $topay) {
                            $holdquantity  += $topay->product_quantity;
                        }
                        if ($request->quantity < $holdquantity) {
                            $messages = "Quantity of Product cant be lower than " . $holdquantity . " because it has been on hold to pay by customer";
                            return resp([], $messages, false);
                        }
                    }

                    $product->name = $request->name;
                    $product->tags = $request->tags;
                    $product->quantity = $request->quantity;
                    $product->description = $request->description;
                    $product->price = $request->price;
                    if (trim($product->capsule_image) != trim($request->capsule_image)) {
                        if (isset($product->productImage)) {
                            $product->clearMediaCollection('productImage');
                        }
                        $product->addMediaFromBase64($request->capsule_image)->toMediaCollection('productImage');
                    }
                    $product->update();

                    $product = Product::where('partner_id', $partner->id)->find($product->id);
                    $product->capsule_image = $product->productImage->ori_img;
                    $product->update();


                    return resp([], "Product updated successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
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

    public function updateStatus(Request $request, Product $product)
    {
        //
        try {
            $request->validate([
                'firebase_token' => ['required', 'exists:partners,firebase_token'],
                'product_status_id' => ['required', 'exists:product_statuses,id'],
            ]);
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                if ($partner != null) {
                    //Action
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    if ($product->partner_id != $partner->id) {
                        return resp([], "Product cannot be updated because it does not belong to the desired partner", false);
                    }
                    if ($product->product_status_id == $request->product_status_id) {
                        return resp([], "Product status already updated", false);
                    }
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $product = Product::where('partner_id', $partner->id)->find($product->id);
                    $product->product_status_id = $request->product_status_id;
                    $product->update();

                    return resp([], "Product status updated successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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
                    if ($product->partner_id == $partnerID) {
                        // Check if the product is soft-deleted
                        if ($product->trashed()) {
                            return resp([], "Product already deleted");
                        } else {
                            $topay = ToPay::where('product_id', $product->id)->where('is_paid', false)->where('status', null)->get()->toArray();
                            if ($topay != null) {
                                $messages = "Product cant be deleted because it has been on hold to pay by customer";
                                return resp([], $messages, false);
                            }
                            // Delete Product in MySQL using the DELETE method
                            $product->delete();
                            return resp([], "Product deleted successfully");
                        }
                    } elseif ($product->partner_id != $partnerID) {
                        return resp([], "Product cannot be deleted because it does not belong to the desired partner", false);
                    }
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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

    public function restore(Product $product, Request $request)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $partner = $auth->getUser($firebase_token);
                $partnerID = Partner::where('firebase_token', $firebase_token)->first()->id;
                if ($partner != null) {
                    //Action
                    if ($product->partner_id == $partnerID) {
                        // Check if the product is soft-deleted
                        if ($product->trashed()) {
                            // Restore Product in MySQL using the RESTORE method
                            $product = Product::withTrashed()->find($product->id);
                            $product->restore();
                            return resp([], "Product restored successfully");
                        } else {
                            return resp([], "Product already restored");
                        }
                    } elseif ($product->partner_id != $partnerID) {
                        return resp([], "Product cannot be restored because it does not belong to the desired partner", false);
                    }
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                return resp([], "Firebase Token is required", false);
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
}
