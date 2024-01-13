<!-- Edit Order modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo/adminfuel/logo-large-removebg-preview.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="" id="editForm" enctype="multipart/form-data">
                    @csrf

                    <!-- Order ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_order_id" class="form-label">Order ID:</label>
                        <input type="text" id="edit_order_id" name="edit_order_id" class="form-control" disabled>
                    </div>

                    <!-- Member ID -->
                    <div class="mb-3">
                        <label for="edit_member_id" class="form-label">Member ID:</label>
                        <input class="form-control" type="text" id="edit_member_id" name="edit_member_id" required>
                    </div>

                    <!-- Amount -->
                    <div class="mb-3">
                        <label for="edit_amount" class="form-label">Amount:</label>
                        <input class="form-control" type="text" id="edit_amount" name="edit_amount" required>
                    </div>

                    <!-- Total Price -->
                    <div class="mb-3">
                        <label for="edit_total_price" class="form-label">Total Price:</label>
                        <input class="form-control" type="text" id="edit_total_price" name="edit_total_price"
                            required>
                    </div>

                    <!-- Method ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_method_id" class="form-label">Method ID:</label>
                        <select class="form-control" id="edit_method_id" name="edit_method_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="1">Method 1</option>
                            <option value="2">Method 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Status ID (select box) -->
                    <div class="mb-3">
                        <label for="edit_status_id" class="form-label">Status ID:</label>
                        <select class="form-control" id="edit_status_id" name="edit_status_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="1">Status 1</option>
                            <option value="2">Status 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label">Last Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        $(document).ready(function() {
            $('#editForm').on('submit', function(e) {
                e.preventDefault();

                //debug
                // console.log(arrEdit);

                // Create an array of serialized tags
                var tagsArray = arrEdit.map(function(tag) {
                    return 'tags[]=' + encodeURIComponent(tag);
                });

                // Join the array into a string
                var tagsString = tagsArray.join('&');
                // var tagsJson = JSON.stringify(arrCreate);
                var form = $(this).serialize() + '&' + tagsString;
                var url = $(this).attr('action');

                //debug
                // console.log(url);

                // $.post(url, form, function(data) {
                //debug
                //     console.log(data);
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
                        ajaxRequestEdit = $.ajax({
                            type: 'POST',
                            url: url,
                            data: form,
                            dataType: 'json',
                            success: function(response) {
                                if (response.success) {
                                    // Close the loading Swal.fire
                                    Swal.close();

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
