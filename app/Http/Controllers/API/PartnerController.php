<?php

namespace App\Http\Controllers\API;

use Carbon\Carbon;
use App\Models\Day;
use App\Models\Rating;
use App\Models\Partner;
use App\Models\Product;
use App\Models\OrderItem;
use App\Models\RestHours;
use Illuminate\Http\Request;
use App\Models\BusinessHours;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\DB;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class PartnerController extends Controller
{
    public function dashboard(Request $request)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = Partner::where('firebase_token', $firebase_token)->first()->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if ($uid != $firebase_token) {
                        return resp([], "Partner Not Matched", false);
                    }
                    $partner = Partner::where('firebase_token', $firebase_token)->first();

                    //--------------------------------------------------------------------------------------------------------------
                    // For Last 12 Months Sales Report
                    //--------------------------------------------------------------------------------------------------------------

                    $last12MonthsSales = OrderItem::selectRaw('sum(product_price * product_quantity) as total_sales, DATE_FORMAT(created_at, "%b") as month')
                        ->where('partner_id', $partner->id)
                        ->where('order_status_id', 6)
                        ->whereBetween('created_at', [Carbon::now()->subMonths(13), Carbon::now()])
                        ->groupBy('month')
                        ->get()->toArray();


                    // // Get the total sales for the year
                    // $totalSales = OrderItem::selectRaw('sum(product_price * product_quantity) as total_sales')
                    //     ->where('partner_id', $partner->id)
                    //     ->where('order_status_id', 6)
                    //     ->whereYear('created_at', $currentYear)
                    //     ->first()->toArray();

                    // // Calculate the percentage of each month's sales
                    // $monthlySalesPercentage = [];
                    // foreach ($monthlySales as $monthlySale) {
                    //     $monthlySalesPercentage[] = [
                    //         'month' => $monthlySale['month'],
                    //         'percentage' => round(($monthlySale['total_sales'] / $totalSales['total_sales']) * 100, 2),
                    //     ];
                    // }

                    // Get the total sales of products in the current month
                    $currentMonth = Carbon::now()->month;

                    $monthlySalesProduct = OrderItem::select('product_name', DB::raw('COUNT(*) as product_count'))
                        ->where('partner_id', $partner->id)
                        ->where('order_status_id', 6)
                        ->whereMonth('created_at', $currentMonth)
                        ->groupBy('product_name')
                        ->get();

                    // Calculate the percentage
                    $totalProductCount = $monthlySalesProduct->sum('product_count'); // Total count of all products

                    $monthlySalesProductPercentage = [];

                    foreach ($monthlySalesProduct as $product) {
                        $productCount = $product->product_count;

                        // Avoid division by zero
                        $percentage = ($totalProductCount > 0) ? round(($productCount / $totalProductCount) * 100, 2) : 0;

                        $monthlySalesProductPercentage[] = [
                            'product' => $product->product_name,
                            'percentage' => $percentage,
                        ];
                    }

                    $starCounts = Rating::where('partner_id', $partner->id)
                        ->join('products', 'ratings.product_id', '=', 'products.id')
                        ->selectRaw('CEIL(AVG(ratings.value)) AS star, COUNT(DISTINCT products.id) AS product_count')
                        ->groupBy('products.id')
                        ->orderBy('products.id')
                        ->get();

                    return resp([
                        'monthly_sales' => $last12MonthsSales,
                        'monthlySalesProduct' =>  $monthlySalesProductPercentage,
                        'ratingStar' => $starCounts,
                    ], "Partner Dashboard Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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

    public function ratingDetail(Request $request)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = Partner::where('firebase_token', $firebase_token)->first()->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if ($uid != $firebase_token) {
                        return resp([], "Partner Not Matched", false);
                    }
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $products = Product::select('id', 'name', 'capsule_image', 'product_status_id')->with('product_status')->where('partner_id', $partner->id)->get()->map(function ($product) {
                        $product->rating = $product->rate();
                        $product->rating_detail = $product->ratings()->with('members')->get()->toArray();
                        return $product;
                    })->toArray();

                    return resp($products, "Partner Rating Detail Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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
     * Display a listing of the resource.
     * Display all the partner
     */
    public function index()
    {
        //bypass without column email and firebase_token
        // $partners =Partner::all();
        $partners = Partner::select(
            'id',
            'partner_name',
            'phone',
            'shop_email',
            'partner_image',
            'shop_name',
            'shop_phone',
            'address',
            'tags',
            'is_break',
            'created_at',
            'updated_at',
            'deleted_at'
        )->with(['days', 'businesshour', 'resthour'])->withTrashed()->get()->all();
        return resp($partners, "Successfully");
    }

    //Show the partner is not break
    public function partnerIndex()
    {
        //bypass without column email and firebase_token
        $partners = Partner::select(
            'id',
            'partner_name',
            'phone',
            'shop_email',
            'partner_image',
            'shop_name',
            'address',
            'tags',
            'is_break',
            'created_at',
            'updated_at',
            'deleted_at'
        )->with(['days', 'businesshour', 'resthour'])
            ->whereHas('businesshour', function ($query) {
                $currentTime = now('Asia/Kuala_Lumpur'); // Malaysia time zone

                $query->where(function ($subQuery) use ($currentTime) {
                    // Check if the current time is within the business hours
                    $subQuery->where('start_time', '<=', $currentTime->format('H:i:s'))
                        ->where('end_time', '>=', $currentTime->format('H:i:s'));
                });
            })
            ->whereDoesntHave('resthour', function ($restQuery) {
                $currentTime = now('Asia/Kuala_Lumpur');

                // Access the business hour start and end times within the closure
                $restQuery->where('start_time', '<=', $currentTime->format('H:i:s'))
                    ->where('end_time', '>=', $currentTime->format('H:i:s'))
                    ->where('is_break', true); // Check if there is no break within business hours
            })
            ->whereHas('days', function ($dayQuery) {
                $currentTime = now('Asia/Kuala_Lumpur');
                $dayOfWeek = strtolower($currentTime->format('l')); // Get the lowercase day name (e.g., monday)

                $dayQuery->where('is_' . $dayOfWeek, 1);
            })
            ->whereHas('products')  // Only show partners with products
            ->where('is_break', false) // Check if the manual is_break status is false
            ->get()->toArray();

        return resp($partners, "Successfully");
    }

    //Get Random code for partner
    public function getRandomCode(Request $request, Partner $partner)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user->uid == $partner->firebase_token) {
                    $partner = Partner::select('shop_name', 'random_code')->where('firebase_token', $firebase_token)->first()->toArray();
                    return resp($partner, "Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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

    public function regenerateQRcode(Request $request, Partner $partner)
    {
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user->uid == $partner->firebase_token) {
                    $partner = Partner::where('firebase_token', $firebase_token)->first();
                    $partner->random_code = md5($partner->id . $partner->firebase_token . now()->timestamp . 'Jiasheng_fuel');
                    $partner->update();

                    $partner = Partner::select('random_code')->where('firebase_token', $firebase_token)->first()->toArray();

                    return resp($partner, "Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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
    public function show(Request $request)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    $partner = Partner::where('firebase_token', $firebase_token)
                        ->with('products', 'days', 'businesshour', 'resthour')
                        ->first(['id', 'partner_name', 'email', 'phone', 'shop_email', 'partner_image', 'shop_name', 'address', 'tags', 'created_at', 'updated_at', 'deleted_at',])
                        ->toArray();

                    return resp($partner, "Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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
     * Show the form for editing the specified resource.
     */
    public function edit(Partner $partner)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Partner $partner)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if ($uid != $firebase_token) {
                        return resp([], "Partner Not Matched", false);
                    }
                    $validatedData = $request->validate([
                        'partner_name' => ['required', 'string', 'max:255'],
                        'email' => ['required', 'lowercase', 'email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'shop_name' => ['required', 'string', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'shop_email' => ['required', 'email', 'max:255', Rule::unique('partners')->ignore($partner->id)],
                        'phone' => ['required', 'string', 'max:11', Rule::unique('partners')->ignore($partner->id)],
                        'address' => ['required', 'string'],
                        'tags' => ['required', 'string'],
                        'is_sunday' => ['sometimes', 'boolean'],
                        'is_monday' => ['sometimes', 'boolean'],
                        'is_tuesday' => ['sometimes', 'boolean'],
                        'is_wednesday' => ['sometimes', 'boolean'],
                        'is_thursday' => ['sometimes', 'boolean'],
                        'is_friday' => ['sometimes', 'boolean'],
                        'is_saturday' => ['sometimes', 'boolean'],
                        'business_start_time' => ['required', 'date_format:H:i'],
                        'business_end_time' => ['required', 'date_format:H:i'],
                    ]);

                    if ($request->is_break == true) {
                        // Validate the time
                        $exceptions = [];
                        if ($request->business_start_time >= $request->business_end_time) {
                            $exceptions[] = '<br>*Business start time must be earlier than business end time.';
                        }

                        if ($request->rest_start_time >= $request->rest_end_time) {
                            $exceptions[] = '<br>*Rest start time must be earlier than rest end time.';
                        }

                        if ($request->business_start_time >= $request->rest_start_time && $request->business_start_time >= $request->rest_end_time) {
                            $exceptions[] = '<br>*Business start time must be earlier than rest start time.';
                        }

                        if ($request->business_end_time <= $request->business_start_time || $request->business_end_time <= $request->rest_start_time) {
                            $exceptions[] = '<br>*Business end time must be later than business start time and rest start time.';
                        }

                        if ($request->rest_start_time >= $request->business_end_time || $request->rest_start_time <= $request->business_start_time) {
                            $exceptions[] = '<br>*Rest start time must be later than business start time and earlier than business end time.';
                        }

                        if ($request->rest_end_time <= $request->business_start_time || $request->rest_end_time > $request->business_end_time) {
                            $exceptions[] = '<br>*Rest end time must be later than business start time and same or earlier than business end time.';
                        }

                        if (!empty($exceptions)) {
                            throw new \Exception(implode(PHP_EOL, $exceptions));
                        }
                    }

                    // //Get the tags request
                    // $tags = $request->input('tags');
                    // //Convert the array into string with comma separated
                    // $tags = Arr::join($tags, ',');

                    //Update Partner in Firebase
                    $properties = [
                        'email' => $validatedData['email'],
                        'emailVerified' => false,
                        'disabled' => false,
                        'displayName' => $validatedData['partner_name'],
                    ];
                    $auth->updateUser($uid, $properties);

                    // Update Partner in MySQL
                    $partner->partner_name = $validatedData['partner_name'];
                    $partner->shop_name = $validatedData['shop_name'];
                    $partner->email = $validatedData['email'];
                    $partner->shop_email = $validatedData['shop_email'];
                    $partner->phone = $validatedData['phone'];
                    $partner->address = $validatedData['address'];
                    $partner->tags = $validatedData['tags'];
                    if (trim($partner->partner_image) != trim($request->partner_image)) {
                        if (isset($partner->avatar)) {
                            $partner->clearMediaCollection('avatar');
                        }
                        $partner->addMediaFromBase64($request->partner_image)->toMediaCollection('avatar');
                    }
                    // Save partner
                    $partner->update();

                    $partner = Partner::find($partner->id);
                    $partner->partner_image = $partner->avatar->ori_img;

                    // Save partner
                    $partner->update();

                    // Update the days record in the database
                    $day = Day::where('partner_id', $partner->id)->first();
                    $day->is_sunday = $validatedData['is_sunday'];
                    $day->is_monday = $validatedData['is_monday'];
                    $day->is_tuesday = $validatedData['is_tuesday'];
                    $day->is_wednesday = $validatedData['is_wednesday'];
                    $day->is_thursday = $validatedData['is_thursday'];
                    $day->is_friday = $validatedData['is_friday'];
                    $day->is_saturday = $validatedData['is_saturday'];

                    // Save partner business's days
                    $day->update();

                    // Update the business hours record in the database
                    $businesshour = BusinessHours::where('partner_id', $partner->id)->first();
                    $businesshour->start_time = $validatedData['business_start_time'];
                    $businesshour->end_time = $validatedData['business_end_time'];

                    // Save partner business's business hours
                    $businesshour->update();

                    if ($request->is_break == true) {
                        // Update the rest hours record in the database
                        $resthour = RestHours::where('partner_id', $partner->id)->first();
                        $resthour->start_time = $request->rest_start_time;
                        $resthour->end_time = $request->rest_end_time;
                        $resthour->is_break = $request->is_break;
                        // Save partner business's rest hours
                        $resthour->update();
                    } else {
                        $resthour = RestHours::where('partner_id', $partner->id)->first();
                        $resthour->is_break = false;
                        // Save partner business's rest hours
                        $resthour->update();
                    }


                    return resp([], "Partner Update Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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

    public function updatePartnerStatus(Request $request, Partner $partner)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != $firebase_token) {
                    $validatedData = $request->validate([
                        'is_break' => ['required', 'boolean'],
                    ]);

                    $partner = Partner::find($partner->id);
                    // Check if all order items have the status "Customer Received Order"
                    $allOrderItemsReceived = $partner->orderItems()
                        ->whereHas('order_status', function ($query) {
                            $query->where('name', 'Customer Received Order');
                        })
                        ->count() == $partner->orderItems()->count();
                    $partner->is_break = $validatedData['is_break'];
                    $partner->update();

                    if ($allOrderItemsReceived) {
                        return resp([], "Partner Is Break Update Successfully");
                    } else {
                        return resp([], "Partner Is Break Update Successfully, But Some Order Items Are Not Received By Customer");
                    }
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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

    public function uploadImage(Request $request, Partner $partner)
    {
        //
        try {
            $firebase_token = $request->firebase_token;
            if ($firebase_token != null) {
                $auth = Firebase::project('merchantfuel')->auth();
                $uid = $partner->firebase_token;
                $user = $auth->getUser($firebase_token);
                if ($user != null) {
                    if ($uid != $firebase_token) {
                        return resp([], "Partner Not Matched", false);
                    }
                    if (trim($partner->partner_image) != trim($request->partner_image)) {
                        if (isset($partner->avatar)) {
                            $partner->clearMediaCollection('avatar');
                        }
                        $partner->addMediaFromBase64($request->partner_image)->toMediaCollection('avatar');
                    }
                    // Save partner
                    $partner->update();

                    $partner = Partner::find($partner->id);
                    $partner->partner_image = $partner->avatar->ori_img;
                    // Save partner
                    $partner->update();


                    return resp([], "Upload Partner Image Successfully");
                } else {
                    return resp([], "Partner Not Matched", false);
                }
            } else {
                throw new \Exception("Unauthorized");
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
    public function destroy(Partner $partner)
    {
        //
    }
}
