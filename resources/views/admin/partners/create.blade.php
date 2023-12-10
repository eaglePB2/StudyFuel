@push('css')
    <style>
        .chip-container {
            display: flex;
            flex-wrap: wrap;
        }

        .chip {
            display: flex;
            align-items: center;
            margin: 5px;
            padding: 5px 10px;
            border-radius: 50px;
            background-color: #f1f1f1;
        }

        .chip span {
            margin-left: 10px;
            cursor: pointer;
        }
    </style>
@endpush

<!-- Signup modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="{{ route('partner.store') }}" id="addForm"
                    enctype="multipart/form-data">
                    {{ csrf_field() }}

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control"
                            value="{{ now() }}" disabled>
                    </div>

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="partner_id" class="form-label">Partner ID:</label>
                        <input type="text" id="partner_id" name="partner_id" class="form-control"
                            value="{{ $partner->id + 1 }}" disabled>
                    </div>

                    <!-- Name (Owner Name) -->
                    <div class="mb-3">
                        <label for="partner_name" class="form-label">Partner Name (Owner Name):</label>
                        <input class="form-control" type="text" id="partner_name" name="partner_name" required
                            placeholder="Michael Zenaty">
                        <div class="invalid-feedback">Please Enter the Owner Name!</div>
                    </div>

                    <!-- Email(Owner Email For Login)-->
                    <div class="mb-3">
                        <label for="mail" class="form-label">Partner Email (Owner Email for Login):</label>
                        <input class="form-control" type="email" id="email" name="email" required
                            placeholder="Michael Zenaty">
                        <div class="invalid-feedback">Please Enter the Owner Name!</div>
                    </div>

                    <!-- Partner Image (file upload) -->
                    <div class="mb-3">
                        <label for="partner_image" class="form-label">Partner Image:</label>
                        <input class="form-control" type="file" id="partner_image" name="partner_image"
                            accept="image/*" required>
                        <div class="invalid-feedback">Example invalid form file feedback</div>
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="tags" class="form-label">Tags:</label>
                        <div id="tagsContainer" class="chip-container">
                            <!-- Tags will be dynamically added here -->
                        </div>
                        <input type="text" id="tagsInput" class="form-control"
                            placeholder="Type and press ',' to create new tags." data-ub-tag-separator=",">
                        <small class="form-text text-muted">Example: Malay food, Western food</small>
                    </div>

                    <!-- Shop Name -->
                    <div class="mb-3">
                        <label for="shop_name" class="form-label">Shop Name:</label>
                        <input class="form-control" type="text" id="shop_name" name="shop_name" required
                            placeholder="Michael's Cafe">
                        <div class="invalid-feedback">Please Enter the Shop Name!</div>
                    </div>

                    <!-- Shop Email -->
                    <div class="mb-3">
                        <label for="shop_email" class="form-label">Shop Email:</label>
                        <input class="form-control" type="email" id="shop_email" name="shop_email" required
                            placeholder="michael@ixora.com">
                    </div>

                    <!-- Phone -->
                    <div class="mb-3">
                        <label for="phone" class="form-label">Phone:</label>
                        <input class="form-control" type="tel" id="phone" name="phone" minlength="10" maxlength="11" required placeholder="0123456789">
                    </div>

                    {{-- <!-- Owner ID (select box) -->
                    <div class="mb-3">
                        <label for="owner_id" class="form-label">Shop Name:</label>
                        <select class="form-control" id="owner_id" name="owner_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="101">Owner 1</option>
                            <option value="102">Owner 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    {{-- <!-- Business Hour ID (select box) -->
                    <div class="mb-3">
                        <label for="business_hour_id" class="form-label">Business Hour ID:</label>
                        <select class="form-control" id="business_hour_id" name="business_hour_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="201">Business Hour 1</option>
                            <option value="202">Business Hour 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Address (Example: G1 ,Plaza Siswa) -->
                    <div class="mb-3">
                        <label for="address" class="form-label">Address:</label>
                        <input class="form-control" type="text" id="address" name="address" required
                            placeholder="G1 ,Plaza Siswa, MMU">
                        <small class="form-text text-muted">Example address: G1 ,Plaza Siswa</small>
                    </div>

                    {{-- <!-- Address (select box) -->
                    <div class="mb-3">
                        <label for="location_id" class="form-label">Address:</label>
                        <select class="form-control" id="location_id" name="location_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="301">Location 1</option>
                            <option value="302">Location 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    {{-- <!-- Rating ID (select box) -->
                    <div class="mb-3">
                        <label for="rating_id" class="form-label">Rating:</label>
                        <select class="form-control" id="rating_id" name="rating_id" required>
                            <!-- Add options dynamically based on your data -->
                            <option value="401">Rating 1</option>
                            <option value="402">Rating 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

{{-- @push('script')
    <script src="use-bootstrap-tag.min.js"></script>
    <script>
        const tags = UseBootstrapTag(document.getElementById('tags'))

        // add value(s)
        tags.addValue('jquery')
        tags.addValue(['jquery', 'script'])
        // remove value(s)
        tags.removeValue('jquery')
        tags.removeValue(['jquery', 'script'])
        // get value(s)
        tags.getValue()
        tags.getValues()
        tags.addValues(['Malay food', 'Western food'])
    </script>
@endpush --}}

@push('script')
    <script>
        var arrCreate = [];
        var counterCreate = 0;
        const tagsInput = document.getElementById('tagsInput');
        const tagsContainer = document.getElementById('tagsContainer');

        tagsInput.addEventListener('keydown', function(e) {
            if (e.key === ',' && this.value.trim() !== '') {
                const tag = this.value.trim();
                arrCreate.push(tag);
                console.log(arrCreate);
                createTagC(tag);
                this.value = ""; // Clear the input field after adding the tag
                e.preventDefault();
            }
        });

        function createTagC(tag) {
            const chipC = document.createElement('div');
            chipC.className = 'chip';
            chipC.innerHTML = `
                <span>${tag}</span>
                <span class="closebtn" onclick="removeTagC(this, ${counterCreate})">&times;</span>
            `;
            tagsContainer.appendChild(chipC);
            counterCreate++;
        }

        function removeTagC(element, counterCreate) {
            tagsContainer.removeChild(element.parentNode);
            arrCreate.splice(counterCreate, 1);

            // Check if there are no more tags, reset arrCreate to an empty array
            if (tagsContainer.childElementCount === 0) {
                arrCreate = [];
            }
        }

        $(document).ready(function() {
            $('#addForm').on('submit', function(e) {
                e.preventDefault();
                console.log(arrCreate);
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
                //     console.log(data);
                // });
                $.ajax({
                    type: 'POST',
                    url: url,
                    data: form,
                    dataType: 'json',
                    success: function(response) {
                        location.reload();
                        if (response.success) {
                            // Display a success SweetAlert2 notification
                            Swal.fire({
                                icon: 'success',
                                title: 'Success!',
                                text: response.success,
                                showCloseButton: true,
                            });
                        }
                    },
                    error: function(xhr, status, error) {
                        // Handle error and show SweetAlert2 message with all error messages
                        const errorMessages = xhr.responseJSON.errors;
                        const formattedErrorMessages = errorMessages ? errorMessages.join('<br>') : 'Unknown error';
                        Swal.fire({
                            icon: 'error',
                            title: 'Error!',
                            html: formattedErrorMessages,
                            timer: 5000,
                            showCloseButton: true,
                        });
                    }
                });
            });
        });
    </script>
@endpush


{{-- @extends('layouts.vertical', ['title' => 'Form Validation', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Merchant', 'page_title' => 'Create'])

    <div class="row">
        <div class="card">
            <div class="card-body">
                <form class="needs-validation" novalidate>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustom01">First name</label>
                        <input type="text" class="form-control" id="validationCustom01" placeholder="First name"
                            value="Mark" required>
                        <div class="valid-feedback">
                            Looks good!
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustom02">Last name</label>
                        <input type="text" class="form-control" id="validationCustom02" placeholder="Last name"
                            value="Otto" required>
                        <div class="valid-feedback">
                            Looks good!
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustomUsername">Username</label>
                        <div class="input-group">
                            <span class="input-group-text" id="inputGroupPrepend">@</span>
                            <input type="text" class="form-control" id="validationCustomUsername" placeholder="Username"
                                aria-describedby="inputGroupPrepend" required>
                            <div class="invalid-feedback">
                                Please choose a username.
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustom03">City</label>
                        <input type="text" class="form-control" id="validationCustom03" placeholder="City" required>
                        <div class="invalid-feedback">
                            Please provide a valid city.
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustom04">State</label>
                        <input type="text" class="form-control" id="validationCustom04" placeholder="State" required>
                        <div class="invalid-feedback">
                            Please provide a valid state.
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label" for="validationCustom05">Zip</label>
                        <input type="text" class="form-control" id="validationCustom05" placeholder="Zip" required>
                        <div class="invalid-feedback">
                            Please provide a valid zip.
                        </div>
                    </div>
                    <div class="mb-3">
                        <div class="form-check">
                            <input type="checkbox" class="form-check-input" id="invalidCheck" required>
                            <label class="form-check-label form-label" for="invalidCheck">Agree to
                                terms
                                and conditions</label>
                            <div class="invalid-feedback">
                                You must agree before submitting.
                            </div>
                        </div>
                    </div>
                    <button class="btn btn-primary" type="submit">Submit form</button>
                </form>
            </div> <!-- end card body-->
        </div> <!-- end card -->
    </div> <!-- end row -->
@endsection --}}
