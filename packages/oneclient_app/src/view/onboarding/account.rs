use freya::prelude::*;
use freya::query::MutationStateData;
use freya::router::RouterContext;
use oneclient_auth::MinecraftAccount;

use crate::components::{Avatar, Button, Icon, IconType, TextInput, use_microsoft_login};
use crate::hooks::{
    AddOfflineAccountKeys, try_accounts, try_default_account, use_accounts,
    mutation_is_running, mutation_ok, use_add_offline_account, use_current_account,
};
use crate::i18n::t;
use crate::routes::Route;
use crate::theme::{colors, rounded, text_size};
use crate::ui::border_all_color;
use crate::view::onboarding::{
    onboarding_illustration, onboarding_nav_action, onboarding_page, step_heading,
};

#[derive(PartialEq)]
pub struct OnboardingAccount;

impl Component for OnboardingAccount {
    fn render(&self) -> impl IntoElement {
        let account_query = use_current_account();
        let accounts_query = use_accounts();
        let msa = use_microsoft_login();
        let offline = use_add_offline_account();
        let offline_pending = mutation_is_running(&offline);
        let username = use_state(String::new);

        let account = try_default_account(&account_query);
        let has_account = account.is_some();
        let accounts = try_accounts(&accounts_query).unwrap_or_default();
        let has_microsoft = accounts.iter().any(MinecraftAccount::is_microsoft);
        let can_create_offline = offline_username_usable(username.read().as_str(), &accounts);
        let mut create_submitted = use_state(|| false);
        let mut continued = use_state(|| false);
        let offline_error = match &*offline.read().state() {
            MutationStateData::Settled { res: Err(error), .. } => Some(error.to_string()),
            _ => None,
        };

        let account_created = mutation_ok(&offline).is_some();
        use_side_effect(move || {
            if *create_submitted.read() && account_created && !*continued.read() {
                continued.set(true);
                let _ = RouterContext::get().replace(Route::OnboardingBundles {});
            }
        });

        let content = rect()
            .vertical()
            .width(Size::fill())
            .spacing(24.)
            .child(step_heading(
                t("oneclient.onboarding.account.title"),
                t("oneclient.onboarding.account.subtitle"),
            ))
            .child(
                rect()
                    .vertical()
                    .width(Size::fill())
                    .spacing(20.)
                    .maybe_child(account.as_ref().map(account_preview))
                    .maybe_child(
                        (!has_microsoft).then(|| {
                            let start = msa.clone();
                            sign_in_card(
                                msa.pending,
                                msa.error.clone(),
                                move |_| start.start(),
                            )
                        }),
                    )
                    .maybe_child(account.is_none().then(|| {
                        offline_profile_card(
                            username,
                            offline_pending,
                            offline_error,
                        )
                    })),
            )
            .into_element();

        let next_offline = offline.clone();
        let mut next_create_submitted = create_submitted;
        let next_username = username;
        let next = move |()| {
            if has_account {
                let _ = RouterContext::get().replace(Route::OnboardingBundles {});
                return;
            }

            let name = next_username.peek().trim().to_string();
            if !offline_username_usable(&name, &accounts) {
                return;
            }

            next_create_submitted.set(true);
            next_offline.mutate(AddOfflineAccountKeys { username: name });
        };
        let next_enabled = has_account || can_create_offline;
        let next_label = if offline_pending {
            t("oneclient.onboarding.account.offline.creating")
        } else {
            t("oneclient.common.next")
        };

        let page = onboarding_page(
            onboarding_illustration(IconType::OnboardingAccount),
            content,
            onboarding_nav_action(
                Some(Route::OnboardingLanguage {}),
                next_label,
                next_enabled && !offline_pending && !msa.pending,
                next,
            ),
        );

        rect()
            .width(Size::fill())
            .height(Size::fill())
            .child(page)
            .maybe_child(msa.popup())
    }
}

fn offline_username_usable(username: &str, accounts: &[MinecraftAccount]) -> bool {
    let username = username.trim();
    let length = username.chars().count();
    (3..=16).contains(&length)
        && username
            .chars()
            .all(|character| character.is_ascii_alphanumeric() || character == '_')
        && !accounts
            .iter()
            .any(|account| account.username.eq_ignore_ascii_case(username))
}

fn account_preview(account: &MinecraftAccount) -> impl IntoElement {
    rect()
        .horizontal()
        .width(Size::fill())
        .spacing(24.)
        .child(
            rect()
                .horizontal()
                .spacing(12.)
                .cross_align(Alignment::Center)
                .child(
                    Avatar::new(account.id.to_string())
                        .width(Size::px(48.))
                        .height(Size::px(48.)),
                )
                .child(
                    rect()
                        .vertical()
                        .spacing(4.)
                        .child(
                            label()
                                .text(account.username.clone())
                                .font_size(text_size(16.))
                                .font_weight(FontWeight::SEMI_BOLD)
                                .color(colors::fg_primary()),
                        )
                        .child(
                            label()
                                .text(format!(
                                    "{} · {}",
                                    if account.is_offline() {
                                        t("oneclient.onboarding.account.offline.badge")
                                    } else {
                                        t("oneclient.onboarding.account.microsoft.badge")
                                    },
                                    account.id
                                ))
                                .font_size(text_size(12.))
                                .color(colors::fg_secondary()),
                        ),
                ),
        )
        .into_element()
}

fn sign_in_card(
    pending: bool,
    error: Option<String>,
    on_add: impl FnMut(Event<PressEventData>) + 'static,
) -> impl IntoElement {
    rect()
        .vertical()
        .spacing(12.)
        .cross_align(Alignment::Start)
        .child(
            Button::new()
                .primary()
                .large()
                .enabled(!pending)
                .on_press(on_add)
                .child(Icon::new(IconType::Globe01).size(16.))
                .text(if pending {
                    t("oneclient.onboarding.account.signing_in")
                } else {
                    t("oneclient.onboarding.account.add")
                }),
        )
        .maybe_child(error.map(|message| {
            rect()
                .horizontal()
                .cross_align(Alignment::Center)
                .spacing(6.)
                .child(
                    Icon::new(IconType::AlertTriangle)
                        .size(13.)
                        .color(colors::danger()),
                )
                .child(
                    label()
                        .text(message)
                        .font_size(text_size(12.))
                        .color(colors::danger()),
                )
                .into_element()
        }))
        .into_element()
}

fn offline_profile_card(
    username: State<String>,
    pending: bool,
    error: Option<String>,
) -> impl IntoElement {
    rect()
        .vertical()
        .width(Size::fill())
        .spacing(10.)
        .padding(Gaps::new_all(16.))
        .corner_radius(rounded(12.))
        .background(colors::page_elevated())
        .border(border_all_color(1., colors::component_border()))
        .child(
            label()
                .text(t("oneclient.onboarding.account.offline.title"))
                .font_size(text_size(15.))
                .font_weight(FontWeight::SEMI_BOLD)
                .color(colors::fg_primary()),
        )
        .child(
            label()
                .text(t("oneclient.onboarding.account.offline.description"))
                .font_size(text_size(12.))
                .color(colors::fg_secondary()),
        )
        .child(
            TextInput::new(username)
                .placeholder(t("oneclient.onboarding.account.offline.username"))
                .compact()
                .width(Size::fill())
                .enabled(!pending),
        )
        .maybe_child(pending.then(|| {
            label()
                .text(t("oneclient.onboarding.account.offline.creating"))
                .font_size(text_size(12.))
                .color(colors::fg_secondary())
        }))
        .maybe_child(error.map(|message| {
            rect()
                .horizontal()
                .cross_align(Alignment::Center)
                .spacing(6.)
                .child(
                    Icon::new(IconType::AlertTriangle)
                        .size(13.)
                        .color(colors::danger()),
                )
                .child(
                    label()
                        .text(message)
                        .font_size(text_size(12.))
                        .color(colors::danger()),
                )
                .into_element()
        }))
        .into_element()
}
