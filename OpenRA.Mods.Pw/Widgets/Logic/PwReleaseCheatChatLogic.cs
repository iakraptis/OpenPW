#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using System.IO;
using OpenRA.GameRules;
using OpenRA.Mods.Common.Traits;
using OpenRA.Mods.Common.Widgets;
using OpenRA.Mods.Pw.Traits;
using OpenRA.Network;
using OpenRA.Widgets;

namespace OpenRA.Mods.Pw.Widgets.Logic
{
	public sealed class PwReleaseCheatChatLogic : ChromeLogic
	{
		[ObjectCreator.UseCtor]
		public PwReleaseCheatChatLogic(Widget widget, World world)
		{
			var entry = widget.Get<TextFieldWidget>("CHAT_TEXTFIELD");
			var submitChat = entry.OnEnterKey;
			entry.OnEnterKey = input =>
			{
				if (PwReleaseCheats.TrySubmit(world, entry.Text))
					entry.Text = "";

				return submitChat(input);
			};
		}

		internal static void ShowCampaignTransition(World world, MapPreview story, MapPreview next)
		{
			var playlist = world.WorldActor.Trait<MusicPlaylist>();
			void Continue()
			{
				if (!Game.IsCurrentWorld(world))
					return;

				playlist.Stop();
				Game.Disconnect();
				Ui.ResetAll();
				if (next != null)
					Game.CreateAndStartLocalServer(next.Uid, [Order.Command($"state {Session.ClientState.Ready}")]);
				else
					Game.LoadShellMap();
			}

			if (Game.IsHeadless || story == null)
			{
				Continue();
				return;
			}

			var folder = Path.GetFileName(story.Path.TrimEnd('/', '\\'));
			var narration = new MusicInfo("content|maps/" + folder + "/outro",
				new MiniYaml(story.Title, [new MiniYamlNode("Extension", "mp3")]));
			narration.Load(world.Map);
			if (!story.TryGetMessage("ending", out var text))
				text = "";

			if (text.Length == 0 && !narration.Exists)
			{
				Continue();
				return;
			}

			world.SetPauseState(true);
			if (narration.Exists)
				playlist.Play(narration);

			Ui.Root.AddChild(new PwBriefingWidget(world, story.Title, text, Continue));
		}
	}
}
