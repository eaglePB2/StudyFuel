<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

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
        // Validate the incoming request
        $request->validate([
            // Add validation rules as needed
        ]);

        // Create a new day record in the database
        Day::create([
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
        return redirect()->route('days.index')->with('success', 'Day created successfully');
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
         // Return a view with details of a specific day
         return view('days.show', compact('day'));
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(string $id)
    {
        // Return a view to edit the details of a specific day
        return view('days.edit', compact('day'));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
         // Validate the incoming request
         $request->validate([
            // Add validation rules as needed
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
    public function destroy(string $id)
    {
                // Delete the day record from the database
                $day->delete();

                // Redirect to the index page or show a success message
                return redirect()->route('days.index')->with('success', 'Day deleted successfully');
    }
}
