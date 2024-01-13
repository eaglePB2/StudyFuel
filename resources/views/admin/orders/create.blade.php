<!-- Create Order modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('order.store') }}" id="addForm"
                    enctype="multipart/form-data">
                    @csrf

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control"
                            value="{{ now() }}" disabled>
                    </div>

                    <!-- Order ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="order_id" class="form-label">Order ID:</label>
                        <input type="text" id="order_id" name="order_id" class="form-control"
                            value="{{ $order->id + 1 }}" disabled>
                    </div>

                    <!-- Member ID -->
                    <div class="mb-3">
                        <label for="member_id" class="form-label">Member ID:</label>
                        <input class="form-control" type="text" id="member_id" name="member_id" required>
                    </div>

                    <!-- Amount -->
                    <div class="mb-3">
                        <label for="amount" class="form-label">Amount:</label>
                        <input class="form-control" type="text" id="amount" name="amount" required>
                    </div>

                    <!-- Total Price -->
                    <div class="mb-3">
                        <label for="total_price" class="form-label">Total Price:</label>
                        <input class="form-control" type="text" id="total_price" name="total_price" required>
                    </div>

                    <!-- Method ID (select box) -->
                    <div class="mb-3">
                        <label for="method_id" class="form-label">Method ID:</label>
                        <select class="form-control" id="method_id" name="method_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="1">Method 1</option>
                            <option value="2">Method 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Status ID (select box) -->
                    <div class="mb-3">
                        <label for="status_id" class="form-label">Status ID:</label>
                        <select class="form-control" id="status_id" name="status_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="1">Status 1</option>
                            <option value="2">Status 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        $(document).ready(function() {
            $('#addForm').on('submit', function(e) {

                e.preventDefault();

                //debug
                // console.log(arrCreate);

                // Create an array of serialized tags
                var tagsArray = arrCreate.map(function(tag) {
                    return 'tags[]=' + encodeURIComponent(tag);
                });

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                // var tagsJson = JSON.stringify(arrCreate);
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');
                // $.post(url, form, function(data) {

                //debug
                //console.log(data);
                // });

                Swal.fire({
                    // icon: 'info',
                    title: 'Processing...',
                    text: 'Please wait while we are processing your request.',
                    showCloseButton: false,
                    showCancelButton: false,
                    showConfirmButton: false, // Hide the OK button
                    allowOutsideClick: false,
                    allowEscapeKey: false,
                    allowEnterKey: false,
                    timerProgressBar: true,
                    willOpen: () => {
                        Swal.showLoading();
                        // Make the AJAX request
                        ajaxRequestCreate = $.ajax({
                            type: 'POST',
                            url: url,
                            data: form,
                            dataType: 'json',
                            success: function(response) {
                                // Close the loading Swal.fire
                                Swal.close();

                                if (response.success) {
                                    // Display a success SweetAlert2 notification
                                    Swal.fire({
                                        icon: 'success',
                                        title: 'Success!',
                                        text: response.success,
                                        showCloseButton: true,
                                        timer: 30000,
                                    }).then((result) => {
                                        // Reload the page
                                        location.reload();
                                    });
                                }
                            },
                            error: function(xhr, status, error) {
                                // Close the loading Swal.fire
                                Swal.close();

                                // Handle error and show SweetAlert2 message with all error messages
                                const errorMessages = xhr.responseJSON.errors;
                                const formattedErrorMessages = errorMessages ?
                                    errorMessages.join('<br>') : 'Unknown error';
                                Swal.fire({
                                    icon: 'error',
                                    title: 'Error!',
                                    html: formattedErrorMessages,
                                    timer: 30000,
                                    showCloseButton: true,
                                });
                            }
                        });
                    },
                });
            });
        });
    </script>
@endpush
