@extends('layouts.vertical', ['title' => 'Product', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Product', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12">
            {{-- <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Product
                    </button>
                </div>
            </div> --}}

            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="basic-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>Product ID</th>
                                            {{-- <th>Partner ID</th> --}}
                                            {{-- <th>Partner Name</th> --}}
                                            <th>Product Name</th>
                                            <th>Partner Name</th>
                                            <th>Partner Email</th>
                                            {{-- <th>Product Description</th> --}}
                                            <th>Tags</th>
                                            <th>Price</th>
                                            {{-- <th>Address</th> --}}
                                            <th>Status</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        @foreach ($products as $product)
                                            <tr>
                                                <td style="vertical-align: middle">{{ $product->id ?? '---' }}</td>
                                                {{-- <td style="vertical-align: middle">{{ $product->partner_id ?? '---' }}</td> --}}
                                                {{-- <td style="vertical-align: middle">
                                                    {{ $product->partner->partner_name ?? '---' }}</td> --}}
                                                <td style="vertical-align: middle">{{ $product->name ?? '---' }}</td>
                                                {{-- <td style="vertical-align: middle">{{ $product->description ?? '---' }}</td> --}}
                                                <td style="vertical-align: middle">{{ $product->partner->partner_name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->partner->email ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->tags ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->price ?? '---' }}</td>
                                                {{-- <td style="vertical-align: middle">{{ $product->partner->address ?? '---' }}
                                                </td> --}}
                                                <td style="vertical-align: middle">
                                                    {{ $product->product_status->name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->created_at ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->updated_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2">
                                                        <button type="button" class="btn btn-light p-1 deleteButton"
                                                            data-product-id="{{ $product->id }}"><i
                                                                class="ri-delete-bin-line"></i></button>
                                                        <a class="btn btn-light p-1"
                                                            href="{{ URL::signedRoute('product.show', ['product' => $product->id]) }}">
                                                            <i class="ri-eye-line"></i>
                                                        </a>
                                                    </div>
                                                </td>
                                            </tr>
                                        @endforeach
                                        <!-- Add more rows as needed -->
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> <!-- end card body-->
            </div> <!-- end card -->
        </div> <!-- end row -->

        {{-- <!-- Our Modal Contents-->
        @include('admin.products.create')
        @include('admin.products.edit') --}}
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection

    @push('script')
        <!-- Delete part -->
        <script>
            let ajaxRequestDelete;

            // Attach a click event listener to the delete button
            document.querySelectorAll('.deleteButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var productId = this.getAttribute('data-product-id');

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('product.destroy', ['product' => ':productId']) }}";

                    // Replace the placeholder with the actual product ID
                    actionUrl = actionUrl.replace(':productId', productId);

                    var url = actionUrl;

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You can only restore this product if you have Super Admin privileges!',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, delete it!'
                    }).then((result) => {
                        // If the user clicks 'Yes', perform the delete action
                        if (result.isConfirmed) {
                            Swal.fire({
                                title: 'Processing...',
                                text: 'Please wait while we are processing your request.',
                                showCloseButton: false,
                                showCancelButton: false,
                                showConfirmButton: false,
                                allowOutsideClick: false,
                                allowEscapeKey: false,
                                allowEnterKey: false,
                                timerProgressBar: true,
                                willOpen: () => {
                                    Swal.showLoading();
                                    // Make the AJAX request
                                    ajaxRequestDelete = $.ajax({
                                        url: url,
                                        method: 'DELETE',
                                        data: {
                                            _token: '{{ csrf_token() }}'
                                        },
                                        success: function(response) {
                                            // Close the loading Swal.fire
                                            Swal.close();
                                            // Display a success SweetAlert2 notification
                                            Swal.fire({
                                                icon: 'success',
                                                title: 'Success!',
                                                text: response
                                                    .success,
                                                timer: 30000,
                                            }).then((result) => {
                                                // Reload the page
                                                location.reload();
                                            });
                                        },
                                        error: function(xhr, status, error) {
                                            // Close the loading Swal.fire
                                            Swal.close();

                                            // Handle error and show SweetAlert2 message with all error messages
                                            const errorMessages = xhr
                                                .responseJSON.errors;
                                            const formattedErrorMessages =
                                                errorMessages ? errorMessages
                                                .join('<br>') : 'Unknown error';
                                            Swal.fire({
                                                icon: 'error',
                                                title: 'Error!',
                                                html: formattedErrorMessages,
                                                timer: 30000,
                                                showCloseButton: true,
                                            });
                                        }
                                    });
                                }
                            });
                        }
                    });
                });
            });
        </script>
    @endpush
