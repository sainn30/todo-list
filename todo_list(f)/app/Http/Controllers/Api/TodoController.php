<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\todo;
use Illuminate\Http\Request;

class TodoController extends Controller
{
    public function index()
    {
        return response()->json(todo::all());
    }


    public function store(Request $request)
    {
        $todo = todo::create($request->all());
        return response()->json($todo, 201);
    }


    public function show(string $id)
    {
        return response()->json(todo::findOrFail($id));
    }


    public function update(Request $request, string $id)
    {
        $todo = todo::findOrFail($id);
        $todo->update($request->all());
        return response()->json($todo);
    }


    public function destroy(string $id)
    {
        todo::destroy($id);
        return response()->json(null, 204);
    }
}
