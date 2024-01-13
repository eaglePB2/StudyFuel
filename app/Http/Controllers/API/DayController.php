<?php

namespace App\Http\Controllers;

use App\Models\Day;
use App\Models\Partner;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Validation\ValidationException;

class DayController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        // Retrieve all days from the database
        $days = Day::all();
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
    public function show(string $id)
    {
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(string $id)
    {
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Day $day, string $id)
    {
        // Validate the incoming request
        $request->validate([
            'is_sunday' => 'required|boolean',
            'is_monday' => 'required|boolean',
            'is_tuesday' => 'required|boolean',
            'is_wednesday' => 'required|boolean',
            'is_thursday' => 'required|boolean',
            'is_friday' => 'required|boolean',
            'is_saturday' => 'required|boolean',
        ]);

        // Update the day record in the database
        $day->update([
            'is_sunday' => $request->input('is_sunday'),
            'is_monday' => $request->input('is_monday'),
            'is_tuesday' => $request->input('is_tuesday'),
            'is_wednesday' => $request->input('is_wednesday'),
            'is_thursday' => $request->input('is_thursday'),
            'is_friday' => $request->input('is_friday'),
            'is_saturday' => $request->input('is_saturday'),
            // Add other fields as needed
        ]);

        // Redirect to the index page or show a success message
        return redirect()->route('days.index')->with('success', 'Day updated successfully');
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Day $day, string $id)
    {
        // Delete the day record from the database
        $day->delete();

        // Redirect to the index page or show a success message
        return redirect()->route('days.index')->with('success', 'Day deleted successfully');
    }
}
